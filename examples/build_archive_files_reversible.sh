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
# even a file or directory created between its check and the move (atomic
# no-target-directory hardlink, or a metadata-complete temp copy linked
# into place): a new entry at an original path is a conflict,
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
  echo '# Moves archived files back. Never overwrites, not even a file or'
  echo '# directory created between the existence check and the move:'
  echo '# restore is an atomic hardlink with no target directory, or a'
  echo '# temp copy in the destination folder that gets exact metadata'
  echo '# before it is linked into place. There is no shell-redirection'
  echo '# fallback: a default ACL on the destination folder ignores umask'
  echo '# and would create a 0600 file as 0644. If linking is unavailable'
  echo '# the restore fails closed and the archived copy is kept. A source'
  echo '# ACL is preserved exactly and verified on the copy path, or the'
  echo '# restore fails closed: applying only the mode would turn the ACL'
  echo '# mask into group permissions the source never granted.'
  echo '# A new entry at an original path'
  echo '# is a conflict (reported, nonzero exit, archived copy kept).'
  echo '# Files that never moved (original present, archive absent) are'
  echo '# skipped. The archived copy is deleted only after the restored'
  echo '# file is verified identical.'
  echo 'set -u'
  printf 'ARCH=%q\n' "$ARCH"
  cat <<'EOS'
same_file(){
  a=$(stat -c '%d:%i' -- "$1" 2>/dev/null); b=$(stat -c '%d:%i' -- "$2" 2>/dev/null)
  [ -n "$a" ] && [ "$a" = "$b" ]
}
metadata_ok(){
  a=$(stat -c '%u:%g:%a:%Y' -- "$1" 2>/dev/null); b=$(stat -c '%u:%g:%a:%Y' -- "$2" 2>/dev/null)
  [ -n "$a" ] && [ "$a" = "$b" ]
}
has_acl(){
  [ "$(ls -l -- "$1" 2>/dev/null | cut -c11)" = "+" ]
}
acl_dump(){
  if command -v getfacl >/dev/null 2>&1; then
    getfacl -cnp -- "$1" 2>/dev/null | sed -e 's/[[:space:]]*#.*$//' -e '/^[[:space:]]*$/d'
  elif command -v python3 >/dev/null 2>&1; then
    # Exact ACL xattr bytes; also covers base ACLs inherited from a
    # default-ACL folder, which ls shows as + like a named ACL.
    python3 - "$1" <<'PY' 2>/dev/null
import os,sys
try:
    print(os.getxattr(sys.argv[1], 'system.posix_acl_access').hex())
except OSError:
    raise SystemExit(1)
PY
  else
    return 1
  fi
}
acl_equal(){
  # Exact ACL equality, required when the archived file carries an ACL.
  # When it does not, acl_safe has already stripped any inherited ACL,
  # or proven its mask stays zero at the archived mode.
  has_acl "$1" || return 0
  a=$(acl_dump "$1"); b=$(acl_dump "$2")
  [ -n "$a" ] && [ "$a" = "$b" ]
}
acl_preservable(){
  # Checked before any content is copied: a source ACL that cannot be
  # read back and reapplied must fail closed, never degrade to mode-only.
  has_acl "$1" || return 0
  { { command -v getfacl >/dev/null 2>&1 && command -v setfacl >/dev/null 2>&1; } \
    || command -v python3 >/dev/null 2>&1; } \
    && [ -n "$(acl_dump "$1")" ]
}
apply_acl(){
  has_acl "$1" || return 0
  acl_preservable "$1" || return 1
  if command -v getfacl >/dev/null 2>&1 && command -v setfacl >/dev/null 2>&1; then
    dump=$(acl_dump "$1")
    [ -n "$dump" ] || return 1
    printf '%s\n' "$dump" | setfacl --set-file=- -- "$2" 2>/dev/null || return 1
  else
    python3 - "$1" "$2" <<'PY' 2>/dev/null || return 1
import os,sys
try:
    data = os.getxattr(sys.argv[1], 'system.posix_acl_access')
    os.setxattr(sys.argv[2], 'system.posix_acl_access', data)
except OSError:
    raise SystemExit(1)
PY
  fi
  acl_equal "$1" "$2"
}
apply_metadata(){
  # 0000 first, so chown cannot briefly grant the new owner more than
  # the source mode/ACL allows; the ACL is then applied exactly, and
  # chmod --reference only restates the source mask as group bits.
  chmod 000 -- "$2" 2>/dev/null &&
  chown --reference="$1" -- "$2" 2>/dev/null &&
  apply_acl "$1" "$2" &&
  chmod --reference="$1" -- "$2" 2>/dev/null &&
  touch -r "$1" -- "$2" 2>/dev/null &&
  metadata_ok "$1" "$2" &&
  acl_equal "$1" "$2"
}
finish_restore(){
  if cmp -s -- "$1" "$2" && rm -- "$1"; then echo "restored $2"; return 0; fi
  echo "restore_failed $2 (archived copy kept)"; return 1
}
remove_if_same(){
  [ "$(stat -c '%d:%i' -- "$1" 2>/dev/null)" = "$2" ] && rm -- "$1"
}
acl_safe(){
  # $1 temp copy (still empty), $2 archived file. A default ACL on the
  # destination folder is inherited by the temp copy; named entries are
  # masked to nothing while the mode is 0600, but chmod --reference to a
  # group/other-readable archived mode would make them effective for
  # people the archived file never granted. Strip ACLs when possible;
  # if they cannot be stripped, proceed only when the archived mode
  # grants nothing to group/other, so the ACL mask stays zero.
  has_acl "$1" || return 0
  # A source ACL replaces the inherited one exactly in apply_acl, and
  # the temp mode 0600 keeps the inherited mask at zero until then.
  if has_acl "$2" && acl_preservable "$2"; then return 0; fi
  if command -v setfacl >/dev/null 2>&1 && setfacl -b -- "$1" 2>/dev/null && ! has_acl "$1"; then
    return 0
  fi
  mode=$(stat -c '%a' -- "$2" 2>/dev/null) || return 1
  [ $((8#$mode & 8#077)) -eq 0 ]
}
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
  dir=$(dirname -- "$p")
  mkdir -p -- "$dir" || { echo "restore_failed $p"; rc=1; continue; }
  # Atomic no-clobber: -T means a directory appearing at $p is a conflict,
  # never a folder to link inside. Verify identity before deleting src.
  if ln -T -- "$src" "$p" 2>/dev/null; then
    if [ -f "$p" ] && [ ! -L "$p" ] && same_file "$src" "$p"; then
      finish_restore "$src" "$p" || rc=1
    else
      echo "restore_failed $p (archived copy kept)"; rc=1
    fi
    continue
  fi
  if [ -e "$p" ] || [ -L "$p" ]; then
    echo "conflict $p (new file in place, archived copy kept)"; rc=1; continue
  fi
  # Cross-filesystem: copy to a temp file in the destination folder,
  # apply and verify exact owner/mode/mtime there, then link it into
  # place atomically. $p never exists with wrong metadata. The temp
  # file is forced to 0600 and checked before any content is written:
  # mktemp creates 0600, but a default ACL on the folder can widen
  # creation modes and ignores umask, so shell redirection into $p
  # (the old fallback) exposed a 0600 file as 0644. There is no such
  # fallback now: if linking is unavailable the restore fails closed,
  # the archived copy is kept, and only our temp file is removed.
  tmp=$(mktemp "$dir/.skavur-restore.XXXXXX" 2>/dev/null) || tmp=""
  if [ -z "$tmp" ]; then
    echo "restore_failed $p (archived copy kept)"; rc=1; continue
  fi
  tmp_id=$(stat -c '%d:%i' -- "$tmp" 2>/dev/null)
  if ! chmod 600 -- "$tmp" 2>/dev/null \
     || [ "$(stat -c '%a' -- "$tmp" 2>/dev/null)" != "600" ] \
     || ! acl_safe "$tmp" "$src" \
     || ! acl_preservable "$src"; then
    remove_if_same "$tmp" "$tmp_id"
    echo "metadata_failed $p (archived copy kept)"; rc=1; continue
  fi
  if ! cat -- "$src" > "$tmp" 2>/dev/null; then
    remove_if_same "$tmp" "$tmp_id"
    echo "restore_failed $p (archived copy kept)"; rc=1; continue
  fi
  if ! apply_metadata "$src" "$tmp"; then
    remove_if_same "$tmp" "$tmp_id"
    echo "metadata_failed $p (archived copy kept)"; rc=1; continue
  fi
  if ln -T -- "$tmp" "$p" 2>/dev/null; then
    if [ -f "$p" ] && [ ! -L "$p" ] && same_file "$tmp" "$p"; then
      remove_if_same "$tmp" "$tmp_id"
      finish_restore "$src" "$p" || rc=1
    else
      remove_if_same "$tmp" "$tmp_id"
      echo "restore_failed $p (archived copy kept)"; rc=1
    fi
    continue
  fi
  remove_if_same "$tmp" "$tmp_id"
  if [ -e "$p" ] || [ -L "$p" ]; then
    echo "conflict $p (new file in place, archived copy kept)"; rc=1; continue
  fi
  echo "restore_failed $p (archived copy kept)"; rc=1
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
  mv -T -- "$f" "$dest"; [ -f "$dest" ] && [ ! -e "$f" ] && [ ! -L "$f" ]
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
