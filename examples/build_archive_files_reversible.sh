#!/usr/bin/env bash
# lane: build
# EXAMPLE: move a list of files into a root-only archive, prove it, auto-rollback on any failure
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
FILES="CHANGE_ME"     # one absolute path per line, from a recon that showed nothing uses them
SERVICES="CHANGE_ME"  # services that must stay in the same state, space separated (may be empty)
ARCH_BASE="/var/lib/skavur-runs"  # archive parent folder
ARCH_OWNER="root:root"            # archive owner; keep root:root in production
# ---- refuse to run until configured ----
for v in FILES SERVICES ARCH_BASE ARCH_OWNER; do case "${!v}" in *CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# Move a list of files (proven unused by a recon first) into a root-only archive folder.
# The manifest is written before the first move, so an interruption at any point
# leaves a rollback that knows every file. Rollback never overwrites, not
# even a file created between its check and the move (atomic hardlink or
# exclusive-create copy): a new file at an original path is a conflict,
# reported with nonzero exit, and the archived copy is kept.
# Prints counts and paths only, never contents. Delete the archive after ~14 days.
set -Eeuo pipefail
TS=$(date -u +%Y%m%dT%H%M%SZ)
ARCH=$ARCH_BASE/env-archive-$TS-$$
fact(){ echo "FACT $*"; }
done_ok(){ echo "state_mutation_performed=$1"; echo restart_performed=false; echo external_send=false; }
fail_preflight(){ fact "$1"; done_ok false; echo "SCRIPT FAILED - preflight, nothing changed"; exit 1; }

# Parse FILES one path per line (spaces in names are kept; newlines are not).
mapfile -t FILE_LIST < <(printf '%s\n' "$FILES" | grep -v '^[[:space:]]*$' || true)
[ "${#FILE_LIST[@]}" -gt 0 ] || fail_preflight "files=empty"
declare -A SEEN
for f in "${FILE_LIST[@]}"; do
  case "$f" in /*) ;; *) fail_preflight "file=$f not_absolute";; esac
  case "$f" in */../*|*/..) fail_preflight "file=$f contains_dotdot";; esac
  case "$f" in "$ARCH_BASE"/*) fail_preflight "file=$f inside_archive_base";; esac
  [ -z "${SEEN[$f]:-}" ] || fail_preflight "file=$f duplicate"
  SEEN[$f]=1
  { [ -f "$f" ] && [ ! -L "$f" ]; } || fail_preflight "file=$f missing_or_not_regular"
done
n=${#FILE_LIST[@]}
fact "before files_in_place=$n"

# Services: must exist (LoadState=loaded) and keep the same state. An unknown
# unit or a failed query is a preflight failure, never "unchanged".
declare -A BEFORE
for s in $SERVICES; do
  props=$(systemctl show "$s" -p LoadState -p ActiveState -p SubState 2>/dev/null) \
    || fail_preflight "service=$s show_failed"
  load=$(printf '%s\n' "$props" | sed -n 's/^LoadState=//p')
  [ "$load" = "loaded" ] || fail_preflight "service=$s load_state=${load:-unknown}"
  BEFORE[$s]=$(printf '%s\n' "$props" | sed -n 's/^ActiveState=//p;s/^SubState=//p' | paste -sd/ -)
  fact "before service=$s state=${BEFORE[$s]}"
done
[ -n "$SERVICES" ] || fact "before services=none_configured"

install -d -m 0700 -o "${ARCH_OWNER%%:*}" -g "${ARCH_OWNER##*:}" "$ARCH" "$ARCH/files"
# Manifest first: every file that may move, before anything moves.
printf '%s\n' "${FILE_LIST[@]}" > "$ARCH/moved.list"
chmod 600 "$ARCH/moved.list"
sync "$ARCH/moved.list" 2>/dev/null || true
{
  echo '#!/usr/bin/env bash'
  echo '# Moves archived files back. Never overwrites, not even a file created'
  echo '# between the existence check and the move: restore is an atomic'
  echo '# hardlink (fails if the path exists), or an exclusive-create copy'
  echo '# across filesystems. A new file at an original path is a conflict'
  echo '# (reported, nonzero exit, archived copy kept). Files that never moved'
  echo '# (original present, archive absent) are skipped.'
  echo 'set -u'
  printf 'ARCH=%q\n' "$ARCH"
  cat <<'EOS'
rc=0
while IFS= read -r p; do
  [ -n "$p" ] || continue
  src="$ARCH/files$p"
  if [ -e "$p" ] || [ -L "$p" ]; then
    if [ -e "$src" ] || [ -L "$src" ]; then echo "conflict $p (new file in place, archived copy kept)"; rc=1;
    else echo "not_moved $p"; fi
    continue
  fi
  if [ ! -f "$src" ] || [ -L "$src" ]; then echo "missing_archived $p"; rc=1; continue; fi
  mkdir -p -- "$(dirname -- "$p")" || { echo "restore_failed $p"; rc=1; continue; }
  # Atomic no-clobber: ln fails if $p appeared since the check above.
  if ln -- "$src" "$p" 2>/dev/null; then
    if rm -- "$src" && [ -f "$p" ]; then echo "restored $p";
    else echo "restore_failed $p"; rc=1; fi
    continue
  fi
  if [ -e "$p" ] || [ -L "$p" ]; then
    echo "conflict $p (new file in place, archived copy kept)"; rc=1; continue
  fi
  # Cross-filesystem (ln cannot link): exclusive-create copy via noclobber,
  # which also fails rather than overwriting if $p appeared meanwhile.
  if ( set -C; cat -- "$src" > "$p" ) 2>/dev/null; then
    chown --reference="$src" -- "$p" 2>/dev/null || true
    chmod --reference="$src" -- "$p" 2>/dev/null || true
    touch -r "$src" -- "$p" 2>/dev/null || true
    if rm -- "$src" && [ -f "$p" ]; then echo "restored $p";
    else echo "restore_failed $p"; rc=1; fi
  elif [ -e "$p" ] || [ -L "$p" ]; then
    echo "conflict_or_partial $p (archived copy kept)"; rc=1
  else
    echo "restore_failed $p"; rc=1
  fi
done < "$ARCH/moved.list"
exit $rc
EOS
} > "$ARCH/rollback.sh"
chmod 700 "$ARCH/rollback.sh"
rollback_and_fail(){
  trap - ERR TERM INT
  if bash "$ARCH/rollback.sh"; then
    done_ok true; echo "SCRIPT FAILED - rolled back (files moved back)"
  else
    done_ok true; echo "SCRIPT FAILED - rollback incomplete, archive kept at $ARCH"
  fi
  exit 1
}
trap rollback_and_fail ERR TERM INT

# The change: one file at a time; manifest already covers every file.
for f in "${FILE_LIST[@]}"; do
  dest="$ARCH/files$f"; install -d -m 0700 "$(dirname -- "$dest")"
  [ ! -e "$dest" ] && [ ! -L "$dest" ]
  mv -- "$f" "$dest"; [ -f "$dest" ] && [ ! -e "$f" ] && [ ! -L "$f" ]
done

# Prove: originals gone, archive complete, archive owner/mode, services unchanged.
gone=0; kept=0
for f in "${FILE_LIST[@]}"; do
  [ ! -e "$f" ] && [ ! -L "$f" ] && gone=$((gone+1))
  [ -f "$ARCH/files$f" ] && kept=$((kept+1))
done
[ "$gone" -eq "$n" ] && [ "$kept" -eq "$n" ]
[ "$(stat -c '%U:%G %a' "$ARCH")" = "$ARCH_OWNER 700" ]
fact "after originals_removed=$gone archived=$kept archive=$ARCH perms=$(stat -c '%U:%G %a' "$ARCH")"
for s in $SERVICES; do
  props=$(systemctl show "$s" -p LoadState -p ActiveState -p SubState 2>/dev/null)
  a=$(printf '%s\n' "$props" | sed -n 's/^ActiveState=//p;s/^SubState=//p' | paste -sd/ -)
  fact "after service=$s state=$a"
  [ "$a" = "${BEFORE[$s]}" ]
done
trap - ERR TERM INT
echo "CARD: $n files moved to archive $ARCH (delete after ~14 days) | rollback: bash $ARCH/rollback.sh"
done_ok true
echo "SCRIPT RAN CORRECTLY - $n files archived, nothing printed from contents"
