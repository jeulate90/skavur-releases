#!/usr/bin/env bash
# lane: build
# EXAMPLE: who would lose access if a home folder becomes 750 (units, containers, processes, log)
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
HOME_DIR="CHANGE_ME"        # e.g. /home/alice
HOME_USER="CHANGE_ME"       # e.g. alice
HOME_UID="CHANGE_ME"        # e.g. 1000
HOME_GROUP="CHANGE_ME"      # e.g. alice
UNITS="CHANGE_ME"           # services that reference the folder, space separated
PROC_ROOT="/proc"           # process table root
# ---- refuse to run until configured ----
for v in HOME_DIR HOME_USER HOME_UID HOME_GROUP UNITS PROC_ROOT; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# Read-only. Question: in the checked scope, does anything that is neither
# the owner nor root, nor in the owner's group, need the home folder?
# Checked scope: the configured units, running containers, running
# processes (cwd, program and open files), and the journal permission-
# denied count. Anything outside that scope is not proven either way.
# Journal lines are counted, never printed: they can contain secrets.
set -uo pipefail
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM
incomplete=0; blockers=0
fact(){ echo "FACT $*"; }; bad(){ echo "FACT $* INCOMPLETE"; incomplete=1; }; block(){ echo "FACT BLOCKER $*"; blockers=$((blockers+1)); }
HOME_DIR=${HOME_DIR%/}
case "$HOME_DIR" in /*) ;; *) bad "home_dir_not_absolute=$HOME_DIR";; esac
in_home(){ case "$1" in "$HOME_DIR"|"$HOME_DIR"/*) return 0;; *) return 1;; esac; }

# Group members: supplementary members plus users whose primary group it is.
members=""
if grp_line=$(getent group "$HOME_GROUP" 2>/dev/null) && [ -n "$grp_line" ]; then
  gid=$(printf '%s' "$grp_line" | cut -d: -f3)
  members=$(printf '%s' "$grp_line" | cut -d: -f4)
  primary=$(getent passwd 2>/dev/null | awk -F: -v g="$gid" '$4==g{print $1}' | paste -sd, -)
  [ -n "$primary" ] && members="${members:+$members,}$primary"
else
  bad "group_lookup_failed=$HOME_GROUP"
fi
ok_user(){ case "$1" in root|0|"$HOME_USER"|"$HOME_UID"|'') return 0;; esac
  case ",$members," in *",$1,"*) return 0;; esac
  # numeric uid whose primary group is the home group
  case "$1" in *[!0-9]*) return 1;; esac
  name=$(getent passwd "$1" 2>/dev/null | cut -d: -f1)
  [ -n "$name" ] && case ",$members," in *",$name,"*) return 0;; esac
  return 1; }

if home_stat=$(stat -c '%U:%G %a' -- "$HOME_DIR" 2>/dev/null); then
  fact "home_mode=$home_stat"
else
  bad "home_stat_failed=$HOME_DIR"
fi
fact "home_group_members=${members:-none}"

# 1. Configured units: user, working directory and home references in the
# properties that can point into the home folder (values never printed
# beyond user/group/state/workdir).
for u in $UNITS; do
  if ! props=$(timeout 10 systemctl show "$u" -p User -p Group -p ActiveState -p WorkingDirectory -p ExecStart -p EnvironmentFiles -p ReadWritePaths -p ReadOnlyPaths 2>/dev/null); then bad "unit=$u show_failed"; continue; fi
  usr=$(printf '%s\n' "$props" | sed -n 's/^User=//p'); grp=$(printf '%s\n' "$props" | sed -n 's/^Group=//p')
  st=$(printf '%s\n' "$props" | sed -n 's/^ActiveState=//p'); wd=$(printf '%s\n' "$props" | sed -n 's/^WorkingDirectory=//p')
  fact "unit=$u user=${usr:-root} group=${grp:--} active=$st workdir=${wd:--}"
  if ! ok_user "${usr:-root}"; then
    if in_home "$wd"; then block "unit=$u runs_as=$usr workdir_in_home"
    elif printf '%s\n' "$props" | HOME_DIR="$HOME_DIR" /usr/bin/python3 -I -B -c '
import os,re,sys
home=os.environ["HOME_DIR"]
# Exact home or a path under it, as a whole path component: matches
# /home/alice, /home/alice/, /home/alice/x and quoted/colon/space forms,
# but not /home/alice2 or /x/home/alice.
pat=re.compile(r"(?<![A-Za-z0-9_.\-/])"+re.escape(home)+r"(?=/|[\s\"'"'"':;,}\]]|$)")
sys.exit(0 if pat.search(sys.stdin.read()) else 1)
'; then block "unit=$u runs_as=$usr references_home"
    else fact "unit=$u non_owner_user=$usr (no home reference in checked properties)"; fi
  fi
done

# 2. Containers: user + mount sources only (never full inspect: it holds env secrets)
if ! command -v docker >/dev/null 2>&1; then
  fact "containers=not_checked_no_docker_command"
elif ids=$(timeout 10 docker -H unix:///var/run/docker.sock ps -q 2>/dev/null); then
  for c in $ids; do
    line=$(timeout 10 docker -H unix:///var/run/docker.sock inspect --format '{{.Name}} user={{.Config.User}} mounts={{range .Mounts}}{{.Source}},{{end}}' "$c" 2>/dev/null) || { bad "container=$c inspect_failed"; continue; }
    fact "container $line"
    mounts=${line##*mounts=}
    cu=$(printf '%s' "$line" | sed -n 's/.* user=\([^ ]*\) .*/\1/p'); cu=${cu%%:*}
    oldIFS=$IFS; IFS=,
    for m in $mounts; do
      if in_home "$m"; then
        ok_user "${cu:-root}" && fact "container_mount_in_home user=${cu:-root} ok" \
          || block "container ${line%% *} user=${cu} mounts_from_home"
      fi
    done
    IFS=$oldIFS
  done
else bad "docker_ps_failed"; fi

# 3. Running processes (not root, not the owner, not in the group) with cwd,
# program or an open file under the home folder.
for d in "$PROC_ROOT"/[0-9]*; do
  [ -d "$d" ] || continue
  uid=$(awk '/^Uid:/{print $2}' "$d/status" 2>/dev/null)
  if [ -z "$uid" ]; then
    [ -d "$d" ] && bad "process=${d##*/} status_unreadable"
    continue
  fi
  ok_user "$uid" && continue
  cwd=$(readlink "$d/cwd" 2>/dev/null); exe=$(readlink "$d/exe" 2>/dev/null)
  hit=""
  in_home "$cwd" && hit="cwd=$cwd"
  in_home "$exe" && hit="${hit:+$hit }exe=$exe"
  if [ -z "$hit" ] && [ -d "$d/fd" ]; then
    for fd in "$d"/fd/*; do
      target=$(readlink "$fd" 2>/dev/null) || continue
      if in_home "$target"; then hit="open_file=$target"; break; fi
    done
  fi
  [ -n "$hit" ] && block "pid=${d##*/} uid=$uid comm=$(cat "$d/comm" 2>/dev/null) $hit"
done

# 4. Permission denied in the journal since the home folder last changed:
# count only, lines never printed.
since=$(stat -c %Z -- "$HOME_DIR" 2>/dev/null || echo 0)
if jl=$(timeout 20 journalctl --since "@$since" --no-pager -o short-iso 2>/dev/null); then
  hits=$(printf '%s\n' "$jl" | grep -ci 'permission denied' || true)
  fact "permission_denied_since_change=$hits since_epoch=$since"
else bad "journal_read"; fi

fact "blockers=$blockers"
echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
if [ "$incomplete" -ne 0 ]; then echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; fi
if [ "$blockers" -ne 0 ]; then echo "SCRIPT FAILED - $blockers blocker(s) in checked scope: consider rollback"; exit 1; fi
echo "SCRIPT RAN CORRECTLY - no blockers in checked scope (see FACT lines for what was checked); outside that scope is not proven"
