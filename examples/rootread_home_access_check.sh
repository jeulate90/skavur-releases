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
# ---- refuse to run until configured ----
for v in HOME_DIR HOME_USER HOME_UID HOME_GROUP UNITS; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# Read-only.
# Question: does anything that is neither the owner nor root, nor in the owner's group,
# need the home folder?
set -uo pipefail
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM
incomplete=0; blockers=0
fact(){ echo "FACT $*"; }; bad(){ echo "FACT $* INCOMPLETE"; incomplete=1; }; block(){ echo "FACT BLOCKER $*"; blockers=$((blockers+1)); }
members=$(getent group "$HOME_GROUP" | cut -d: -f4)
ok_user(){ case "$1" in root|0|"$HOME_USER"|"$HOME_UID"|'') return 0;; esac; case ",$members," in *",$1,"*) return 0;; esac; return 1; }

fact "home_mode=$(stat -c '%U:%G %a' "$HOME_DIR")"
fact "home_group_members=${members:-none}"

# 1. Effective user of every unit that references the home folder (drop-ins included)
for u in $UNITS; do
  if ! props=$(timeout 10 systemctl show "$u" -p User -p Group -p ActiveState -p WorkingDirectory 2>/dev/null); then bad "unit=$u show_failed"; continue; fi
  usr=$(printf '%s\n' "$props" | sed -n 's/^User=//p'); grp=$(printf '%s\n' "$props" | sed -n 's/^Group=//p')
  st=$(printf '%s\n' "$props" | sed -n 's/^ActiveState=//p'); wd=$(printf '%s\n' "$props" | sed -n 's/^WorkingDirectory=//p')
  fact "unit=$u user=${usr:-root} group=${grp:--} active=$st workdir=${wd:--}"
  ok_user "${usr:-root}" || case "$wd" in "$HOME_DIR"*) block "unit=$u runs_as=$usr workdir_in_home";; *) fact "unit=$u non_owner_user=$usr (workdir outside home)";; esac
done

# 2. Containers: user + mount sources only (never full inspect: it holds env secrets)
if ids=$(timeout 10 docker -H unix:///var/run/docker.sock ps -q 2>/dev/null); then
  for c in $ids; do
    line=$(timeout 10 docker -H unix:///var/run/docker.sock inspect --format '{{.Name}} user={{.Config.User}} mounts={{range .Mounts}}{{.Source}},{{end}}' "$c" 2>/dev/null) || { bad "container=$c inspect_failed"; continue; }
    fact "container $line"
    case "$line" in *"mounts="*"$HOME_DIR"*)
      cu=$(printf '%s' "$line" | sed -n 's/.* user=\([^ ]*\) .*/\1/p'); cu=${cu%%:*}
      ok_user "${cu:-root}" && fact "container_mount_in_home user=${cu:-root} ok" || block "container ${line%% *} user=${cu} mounts_from_home";;
    esac
  done
else bad "docker_ps_failed"; fi

# 3. Running processes (not root, not the owner) with cwd or program under the home folder
for d in /proc/[0-9]*; do
  uid=$(awk '/^Uid:/{print $2}' "$d/status" 2>/dev/null) || continue
  [ -n "$uid" ] || continue; ok_user "$uid" && continue
  cwd=$(readlink "$d/cwd" 2>/dev/null); exe=$(readlink "$d/exe" 2>/dev/null)
  case "$cwd $exe" in *"$HOME_DIR"*) block "pid=${d#/proc/} uid=$uid comm=$(cat "$d/comm" 2>/dev/null) cwd=$cwd";; esac
done

# 4. Permission denied in the journal since the change (all units), count + last 5
since=$(stat -c %Z "$HOME_DIR")
if jl=$(timeout 20 journalctl --since "@$since" --no-pager -o short-iso 2>/dev/null); then
  hits=$(printf '%s\n' "$jl" | grep -i 'permission denied' | grep -v 'skavur-exec' || true)
  fact "permission_denied_since_change=$(printf '%s' "$hits" | grep -c . || true) since_epoch=$since"
  printf '%s\n' "$hits" | grep . | tail -n 5 | cut -c1-220 | sed 's/^/LOG /'
else bad "journal_read"; fi

fact "blockers=$blockers"
echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
if [ "$incomplete" -ne 0 ]; then echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; fi
if [ "$blockers" -ne 0 ]; then echo "SCRIPT FAILED - $blockers blocker(s): consider rollback"; exit 1; fi
echo "SCRIPT RAN CORRECTLY - home 750 verified: no non-owner user needs it"
