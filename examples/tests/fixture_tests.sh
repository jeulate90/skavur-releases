#!/usr/bin/env bash
# Fixture tests for the Skavur examples. Synthetic canaries only, no real
# credentials, no production paths. Run: bash examples/tests/fixture_tests.sh
set -uo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT
cd "$TMP"
mkdir -m 700 "$TMP/gnupg"; export GNUPGHOME="$TMP/gnupg"
failures=0
pass(){ echo "PASS $1"; }
fail(){ echo "FAIL $1"; failures=$((failures+1)); }
check(){ # name condition...
  local name=$1; shift
  if "$@"; then pass "$name"; else fail "$name"; fi
}
contains(){ grep -Fq -- "$2" "$1"; }
not_contains(){ ! grep -Fq -- "$2" "$1"; }
# Copy an example and fill its CONFIGURE block: configure src dst KEY=VALUE...
configure(){
  local src=$1 dst=$2; shift 2
  cp "$src" "$dst"
  local kv key val
  for kv in "$@"; do
    key=${kv%%=*}; val=${kv#*=}
    # Replace the first KEY=... line (the CONFIGURE assignment).
    python3 - "$dst" "$key" "$val" <<'PY'
import re,sys
path,key,val=sys.argv[1],sys.argv[2],sys.argv[3]
text=open(path).read()
esc=val.replace('\\','\\\\').replace('"','\\"').replace('$','\\$').replace('`','\\`')
new,n=re.subn(r'(?m)^((?:export )?)'+re.escape(key)+r'=.*$',
              lambda m: m.group(1)+key+'="'+esc+'"',text,count=1)
if n!=1: raise SystemExit(f"configure {key}: {n} replacements")
open(path,'w').write(new)
PY
  done
}

for f in "$HERE"/*.sh; do bash -n "$f" || fail "bash -n $f"; done
pass "bash -n all examples"
provider='cod''ex-backups'
if grep -Fq "$provider" "$HERE"/*.sh; then fail "no provider-specific backup folder"; else pass "no provider-specific backup folder"; fi

# ---------- archive: success, rollback conflict, interruption ----------
A=$TMP/archive; mkdir -p "$A/src" "$A/base" "$A/bin"
printf 'one\n' > "$A/src/one.txt"
printf 'two\n' > "$A/src/two words.txt"
cat > "$A/bin/systemctl" <<'EOS'
#!/usr/bin/env bash
case "$1" in
  is-active) echo active;;
  show) printf 'LoadState=loaded\nActiveState=active\nSubState=running\n';;
  *) exit 1;;
esac
EOS
chmod +x "$A/bin/systemctl"
configure "$HERE/build_archive_files_reversible.sh" "$A/run.sh" \
  "FILES=$A/src/one.txt
$A/src/two words.txt" \
  "SERVICES=svc" "ARCH_BASE=$A/base" "ARCH_OWNER=$(id -un):$(id -gn)"
PATH="$A/bin:$PATH" bash "$A/run.sh" > "$A/out" 2>&1; rc=$?
check "archive exit 0" test "$rc" -eq 0
check "archive originals gone" test ! -e "$A/src/one.txt"
arch=$(find "$A/base" -maxdepth 1 -type d -name 'env-archive-*' | head -n1)
check "archive rollback exists" test -x "$arch/rollback.sh"
# A new file at an original path must not be overwritten or claimed restored.
printf 'new\n' > "$A/src/one.txt"
bash "$arch/rollback.sh" > "$A/rb.out" 2>&1; rc=$?
check "rollback conflict exits nonzero" test "$rc" -ne 0
check "rollback conflict keeps new file" contains "$A/src/one.txt" "new"
check "rollback restores other file" contains "$A/src/two words.txt" "two"
check "rollback does not claim conflict restored" not_contains "$A/rb.out" "restored $A/src/one.txt"

# Race (B-R01): a file created between the existence check and the move
# must not be overwritten. Stub ln and mv so whichever the rollback uses
# creates the destination first, then delegates to the real command.
A2=$TMP/archive-race; mkdir -p "$A2/src" "$A2/base" "$A2/bin"
printf 'orig\n' > "$A2/src/r.txt"
cp "$A/bin/systemctl" "$A2/bin/systemctl"
configure "$HERE/build_archive_files_reversible.sh" "$A2/run.sh" \
  "FILES=$A2/src/r.txt" "SERVICES=svc" "ARCH_BASE=$A2/base" \
  "ARCH_OWNER=$(id -un):$(id -gn)"
PATH="$A2/bin:$PATH" bash "$A2/run.sh" > "$A2/out" 2>&1; rc=$?
check "race archive exit 0" test "$rc" -eq 0
arch2=$(find "$A2/base" -maxdepth 1 -type d -name 'env-archive-*' | head -n1)
for tool in ln mv; do
  cat > "$A2/bin/$tool" <<EOS
#!/usr/bin/env bash
[ -e "$A2/src/r.txt" ] || printf 'race-new\n' > "$A2/src/r.txt"
exec /bin/$tool "\$@"
EOS
  chmod +x "$A2/bin/$tool"
done
PATH="$A2/bin:$PATH" bash "$arch2/rollback.sh" > "$A2/rb.out" 2>&1; rc=$?
check "race rollback exits nonzero" test "$rc" -ne 0
check "race rollback keeps new file" contains "$A2/src/r.txt" "race-new"
check "race rollback keeps archived copy" test -f "$arch2/files$A2/src/r.txt"

# Cross-filesystem: ln from the archive fails (EXDEV), destination absent,
# so the rollback must restore via a temp copy in the destination folder
# linked into place, preserving mode.
A3=$TMP/archive-xfs; mkdir -p "$A3/src" "$A3/base" "$A3/bin"
printf 'xfs\n' > "$A3/src/x.txt"; chmod 640 "$A3/src/x.txt"
cp "$A/bin/systemctl" "$A3/bin/systemctl"
configure "$HERE/build_archive_files_reversible.sh" "$A3/run.sh" \
  "FILES=$A3/src/x.txt" "SERVICES=svc" "ARCH_BASE=$A3/base" \
  "ARCH_OWNER=$(id -un):$(id -gn)"
PATH="$A3/bin:$PATH" bash "$A3/run.sh" > "$A3/out" 2>&1; rc=$?
check "xfs archive exit 0" test "$rc" -eq 0
arch3=$(find "$A3/base" -maxdepth 1 -type d -name 'env-archive-*' | head -n1)
cat > "$A3/bin/ln" <<EOS
#!/usr/bin/env bash
case "\$*" in *"$arch3"*) exit 1;; *) exec /bin/ln "\$@";; esac
EOS
chmod +x "$A3/bin/ln"
PATH="$A3/bin:$PATH" bash "$arch3/rollback.sh" > "$A3/rb.out" 2>&1; rc=$?
check "xfs rollback exit 0" test "$rc" -eq 0
check "xfs rollback restores content" contains "$A3/src/x.txt" "xfs"
check "xfs rollback preserves mode" test "$(stat -c %a "$A3/src/x.txt")" = 640

# Directory race (B-R01): a directory created at the destination between
# the check and ln must be a conflict. Plain ln would link inside it and
# the rollback would then delete the archived copy.
A4=$TMP/archive-dir-race; mkdir -p "$A4/src" "$A4/base" "$A4/bin"
printf 'dir-race\n' > "$A4/src/d.txt"
cp "$A/bin/systemctl" "$A4/bin/systemctl"
configure "$HERE/build_archive_files_reversible.sh" "$A4/run.sh" \
  "FILES=$A4/src/d.txt" "SERVICES=svc" "ARCH_BASE=$A4/base" \
  "ARCH_OWNER=$(id -un):$(id -gn)"
PATH="$A4/bin:$PATH" bash "$A4/run.sh" > "$A4/out" 2>&1; rc=$?
check "dir race archive exit 0" test "$rc" -eq 0
arch4=$(find "$A4/base" -maxdepth 1 -type d -name 'env-archive-*' | head -n1)
cat > "$A4/bin/ln" <<EOS
#!/usr/bin/env bash
[ -e "$A4/src/d.txt" ] || mkdir -- "$A4/src/d.txt"
exec /bin/ln "\$@"
EOS
chmod +x "$A4/bin/ln"
PATH="$A4/bin:$PATH" bash "$arch4/rollback.sh" > "$A4/rb.out" 2>&1; rc=$?
check "dir race rollback exits nonzero" test "$rc" -ne 0
check "dir race keeps directory" test -d "$A4/src/d.txt"
check "dir race keeps archived copy" test -f "$arch4/files$A4/src/d.txt"
check "dir race does not claim restored" not_contains "$A4/rb.out" "restored $A4/src/d.txt"

# Metadata failure (B-R01): cross-filesystem copy of a 0600 file must never
# be exposed as 0644, and a failed metadata step must keep the archived
# copy, remove the partial restore and exit nonzero.
A5=$TMP/archive-metadata; mkdir -p "$A5/src" "$A5/base" "$A5/bin"
printf 'secret\n' > "$A5/src/m.txt"; chmod 600 "$A5/src/m.txt"
cp "$A/bin/systemctl" "$A5/bin/systemctl"
configure "$HERE/build_archive_files_reversible.sh" "$A5/run.sh" \
  "FILES=$A5/src/m.txt" "SERVICES=svc" "ARCH_BASE=$A5/base" \
  "ARCH_OWNER=$(id -un):$(id -gn)"
PATH="$A5/bin:$PATH" bash "$A5/run.sh" > "$A5/out" 2>&1; rc=$?
check "metadata archive exit 0" test "$rc" -eq 0
arch5=$(find "$A5/base" -maxdepth 1 -type d -name 'env-archive-*' | head -n1)
printf '#!/usr/bin/env bash\nexit 1\n' > "$A5/bin/ln"; chmod +x "$A5/bin/ln"
cat > "$A5/bin/chmod" <<EOS
#!/usr/bin/env bash
for last; do :; done
stat -c %a -- "\$last" >> "$A5/chmod-modes"
exit 1
EOS
chmod +x "$A5/bin/chmod"
( umask 022; PATH="$A5/bin:$PATH" bash "$arch5/rollback.sh" > "$A5/rb.out" 2>&1 ); rc=$?
check "metadata failure exits nonzero" test "$rc" -ne 0
check "metadata failure keeps archived copy" test -f "$arch5/files$A5/src/m.txt"
check "metadata failure removes partial" test ! -e "$A5/src/m.txt"
check "metadata copy never exposed 644" not_contains "$A5/chmod-modes" "644"
check "metadata failure does not claim restored" not_contains "$A5/rb.out" "restored $A5/src/m.txt"

# Default ACL (B-R01): a destination directory with a default ACL ignores
# umask, so shell redirection creates 0644 even under umask 777. Rollback
# of a 0600 file must never expose it that way: with ln unavailable it
# must fail closed (archived copy kept, nothing at the destination), and
# the cross-filesystem temp copy must stay 0600 until metadata is applied.
A6=$TMP/archive-acl; mkdir -p "$A6/src" "$A6/base" "$A6/bin"
if command -v setfacl >/dev/null 2>&1; then
  setfacl -d -m u::rwx,g::r-x,o::r-x "$A6/src" 2>/dev/null || true
fi
if [ ! -e "$A6/src/probe" ]; then
  python3 - "$A6/src" <<'PY' 2>/dev/null || true
import os,struct,sys
def acl(e): return struct.pack('<I',2)+b''.join(struct.pack('<HHI',t,p,i) for t,p,i in e)
os.setxattr(sys.argv[1],'system.posix_acl_default',
  acl([(1,7,0xffffffff),(4,5,0xffffffff),(16,5,0xffffffff),(32,5,0xffffffff)]))
PY
fi
( umask 777; set -C; : > "$A6/src/probe" ) 2>/dev/null || true
if [ "$(stat -c %a "$A6/src/probe" 2>/dev/null)" = 644 ]; then
  rm -f "$A6/src/probe"
  printf 'acl-secret\n' > "$A6/src/a.txt"; chmod 600 "$A6/src/a.txt"
  cp "$A/bin/systemctl" "$A6/bin/systemctl"
  configure "$HERE/build_archive_files_reversible.sh" "$A6/run.sh" \
    "FILES=$A6/src/a.txt" "SERVICES=svc" "ARCH_BASE=$A6/base" \
    "ARCH_OWNER=$(id -un):$(id -gn)"
  PATH="$A6/bin:$PATH" bash "$A6/run.sh" > "$A6/out" 2>&1; rc=$?
  check "acl archive exit 0" test "$rc" -eq 0
  arch6=$(find "$A6/base" -maxdepth 1 -type d -name 'env-archive-*' | head -n1)
  # ln unavailable: no unsafe exclusive-create fallback may run.
  printf '#!/usr/bin/env bash\nexit 1\n' > "$A6/bin/ln"; chmod +x "$A6/bin/ln"
  PATH="$A6/bin:$PATH" bash "$arch6/rollback.sh" > "$A6/rb.out" 2>&1; rc=$?
  check "acl rollback without ln fails closed" test "$rc" -ne 0
  check "acl rollback without ln creates nothing" test ! -e "$A6/src/a.txt"
  check "acl rollback without ln keeps archived copy" test -f "$arch6/files$A6/src/a.txt"
  check "acl rollback without ln does not claim restored" not_contains "$A6/rb.out" "restored $A6/src/a.txt"
  # Cross-filesystem: ln fails only from the archive, temp link succeeds.
  # Record the temp mode at every chmod; it must never be 644.
  cat > "$A6/bin/ln" <<EOS
#!/usr/bin/env bash
case "\$*" in *"$arch6"*) exit 1;; *) exec /bin/ln "\$@";; esac
EOS
  chmod +x "$A6/bin/ln"
  cat > "$A6/bin/chmod" <<EOS
#!/usr/bin/env bash
for last; do :; done
stat -c %a -- "\$last" >> "$A6/chmod-modes"
exec /bin/chmod "\$@"
EOS
  chmod +x "$A6/bin/chmod"
  PATH="$A6/bin:$PATH" bash "$arch6/rollback.sh" > "$A6/rb2.out" 2>&1; rc=$?
  check "acl xfs rollback exit 0" test "$rc" -eq 0
  check "acl xfs rollback restores content" contains "$A6/src/a.txt" "acl-secret"
  check "acl xfs rollback preserves mode 600" test "$(stat -c %a "$A6/src/a.txt")" = 600
  check "acl chmod modes recorded" test -s "$A6/chmod-modes"
  check "acl temp copy never exposed 644" not_contains "$A6/chmod-modes" "644"
else
  rm -f "$A6/src/probe"
  pass "acl tests skipped (no default ACL support here)"
fi

# Source ACL (B-R01): the archived file itself carries a named-user ACL
# (user:1000 read, group::---, mask r--, so mode 640). The cross-filesystem
# copy must preserve that ACL exactly and verify it, or fail closed with
# the archived copy kept. Losing the ACL and applying mode 640 grants the
# owning group read the source never gave it, while claiming success.
A7=$TMP/archive-src-acl; mkdir -p "$A7/src" "$A7/base" "$A7/bin"
printf 'src-acl-secret\n' > "$A7/src/s.txt"; chmod 600 "$A7/src/s.txt"
if command -v setfacl >/dev/null 2>&1; then
  setfacl -m u:1000:r--,g::---,m::r-- "$A7/src/s.txt" 2>/dev/null || true
fi
if [ "$(ls -l -- "$A7/src/s.txt" 2>/dev/null | cut -c11)" != "+" ]; then
  python3 - "$A7/src/s.txt" <<'PY' 2>/dev/null || true
import os,struct,sys
def acl(e): return struct.pack('<I',2)+b''.join(struct.pack('<HHI',t,p,i) for t,p,i in e)
os.setxattr(sys.argv[1],'system.posix_acl_access',
  acl([(1,6,0xffffffff),(2,4,1000),(4,0,0xffffffff),(16,4,0xffffffff),(32,0,0xffffffff)]))
PY
fi
if [ "$(ls -l -- "$A7/src/s.txt" 2>/dev/null | cut -c11)" = "+" ] \
   && [ "$(stat -c %a "$A7/src/s.txt")" = 640 ]; then
  cp "$A/bin/systemctl" "$A7/bin/systemctl"
  configure "$HERE/build_archive_files_reversible.sh" "$A7/run.sh" \
    "FILES=$A7/src/s.txt" "SERVICES=svc" "ARCH_BASE=$A7/base" \
    "ARCH_OWNER=$(id -un):$(id -gn)"
  PATH="$A7/bin:$PATH" bash "$A7/run.sh" > "$A7/out" 2>&1; rc=$?
  check "src acl archive exit 0" test "$rc" -eq 0
  arch7=$(find "$A7/base" -maxdepth 1 -type d -name 'env-archive-*' | head -n1)
  check "src acl archived copy keeps ACL" \
    test "$(ls -l -- "$arch7/files$A7/src/s.txt" 2>/dev/null | cut -c11)" = "+"
  if command -v getfacl >/dev/null 2>&1; then
    getfacl -cnp -- "$arch7/files$A7/src/s.txt" > "$A7/acl.before" 2>/dev/null || true
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$arch7/files$A7/src/s.txt" > "$A7/acl.before" 2>/dev/null <<'PY' || true
import os,sys
print(os.getxattr(sys.argv[1], 'system.posix_acl_access').hex())
PY
  fi
  # Cross-filesystem: ln fails only from the archive, temp link succeeds.
  cat > "$A7/bin/ln" <<EOS
#!/usr/bin/env bash
case "\$*" in *"$arch7"*) exit 1;; *) exec /bin/ln "\$@";; esac
EOS
  chmod +x "$A7/bin/ln"
  PATH="$A7/bin:$PATH" bash "$arch7/rollback.sh" > "$A7/rb.out" 2>&1; rc=$?
  if { command -v getfacl >/dev/null 2>&1 && command -v setfacl >/dev/null 2>&1; } \
     || command -v python3 >/dev/null 2>&1; then
    check "src acl xfs rollback exit 0" test "$rc" -eq 0
    check "src acl xfs rollback restores content" contains "$A7/src/s.txt" "src-acl-secret"
    check "src acl xfs rollback preserves mode 640" test "$(stat -c %a "$A7/src/s.txt")" = 640
    if command -v getfacl >/dev/null 2>&1; then
      getfacl -cnp -- "$A7/src/s.txt" > "$A7/acl.after" 2>/dev/null || true
    else
      python3 - "$A7/src/s.txt" > "$A7/acl.after" 2>/dev/null <<'PYEOF' || true
import os,sys
print(os.getxattr(sys.argv[1], 'system.posix_acl_access').hex())
PYEOF
    fi
    check "src acl xfs rollback preserves exact ACL" cmp -s "$A7/acl.before" "$A7/acl.after"
  else
    # No ACL tools and no python3: preserving the ACL cannot be
    # verified, so the copy path must fail closed instead of
    # granting group read.
    check "src acl xfs rollback without ACL tools fails closed" test "$rc" -ne 0
    check "src acl xfs rollback without ACL tools creates nothing" test ! -e "$A7/src/s.txt"
    check "src acl xfs rollback without ACL tools keeps archived copy" \
      test -f "$arch7/files$A7/src/s.txt"
    check "src acl archived ACL intact after failed rollback" \
      test "$(ls -l -- "$arch7/files$A7/src/s.txt" 2>/dev/null | cut -c11)" = "+"
    check "src acl rollback does not claim restored" \
      not_contains "$A7/rb.out" "restored $A7/src/s.txt"
  fi
else
  pass "src acl tests skipped (no ACL support here)"
fi

# Interruption right after a move: manifest must already know the file.
B=$TMP/interrupt; mkdir -p "$B/src" "$B/base" "$B/bin"
printf 'x\n' > "$B/src/x.txt"
cp "$A/bin/systemctl" "$B/bin/systemctl"
cat > "$B/bin/mv" <<'EOS'
#!/usr/bin/env bash
/bin/mv "$@"; rc=$?
if [ ! -e "$MV_KILL_MARKER" ]; then : > "$MV_KILL_MARKER"; kill -TERM "$PPID"; fi
exit $rc
EOS
chmod +x "$B/bin/mv"
configure "$HERE/build_archive_files_reversible.sh" "$B/run.sh" \
  "FILES=$B/src/x.txt" "SERVICES=svc" "ARCH_BASE=$B/base" \
  "ARCH_OWNER=$(id -un):$(id -gn)"
MV_KILL_MARKER="$B/killed" PATH="$B/bin:$PATH" bash "$B/run.sh" > "$B/out" 2>&1; rc=$?
check "interrupted archive exits nonzero" test "$rc" -ne 0
check "interrupted archive rolled back" contains "$B/src/x.txt" "x"

# Unknown service must fail preflight, before anything moves.
C=$TMP/badsvc; mkdir -p "$C/src" "$C/base" "$C/bin"
printf 'y\n' > "$C/src/y.txt"
cat > "$C/bin/systemctl" <<'EOS'
#!/usr/bin/env bash
case "$1" in
  is-active) echo inactive; exit 3;;
  show) printf 'LoadState=not-found\nActiveState=inactive\nSubState=dead\n';;
  *) exit 1;;
esac
EOS
chmod +x "$C/bin/systemctl"
configure "$HERE/build_archive_files_reversible.sh" "$C/run.sh" \
  "FILES=$C/src/y.txt" "SERVICES=nosuch" "ARCH_BASE=$C/base" \
  "ARCH_OWNER=$(id -un):$(id -gn)"
PATH="$C/bin:$PATH" bash "$C/run.sh" > "$C/out" 2>&1; rc=$?
check "unknown service fails" test "$rc" -ne 0
check "unknown service moves nothing" test -e "$C/src/y.txt"

# ---------- backup restore test: quoted credential never printed ----------
D=$TMP/backup; mkdir -p "$D/outbox" "$D/bin" "$D/tree"
printf 'hello\n' > "$D/tree/file.txt"
canary='Canary$ecret-12345'
tar -czf - -C "$D/tree" file.txt | gpg --batch --quiet --pinentry-mode loopback \
  --passphrase "$canary" --symmetric --cipher-algo AES256 \
  -o "$D/outbox/backup.tgz.gpg"
printf 'BACKUP_PASSPHRASE=%s\n' "$canary" > "$D/backup.env"
cat > "$D/backup-prog" <<EOF
#!/usr/bin/env bash
gpg --batch --passphrase "$canary" --symmetric backup.tar
gpg --batch --passphrase "\$BACKUP_PASSPHRASE" --symmetric backup.tar
gpg --batch --passphrase "--FlagCanary-999" --symmetric backup.tar
gpg --batch --FlagCanary2-888 --symmetric backup.tar
EOF
cat > "$D/bin/systemctl" <<EOF
#!/usr/bin/env bash
echo "$D/backup.env"
EOF
chmod +x "$D/bin/systemctl"
configure "$HERE/rootread_backup_restore_test.sh" "$D/run.sh" \
  "OUTBOX=$D/outbox" "PROG=$D/backup-prog" "UNIT=backup.service"
EXPECT_MIN=1 PATH="$D/bin:$PATH" bash "$D/run.sh" > "$D/out" 2>&1; rc=$?
check "backup decrypt-list exit 0" test "$rc" -eq 0
check "backup canary not printed" not_contains "$D/out" "$canary"
check "backup claim is decrypt-and-list only" contains "$D/out" "decrypt-and-list"
check "backup flag-shaped passphrase not printed" not_contains "$D/out" "FlagCanary"
check "backup GPGLINE still names known options" contains "$D/out" "passphrase"

# ---------- home access: journal masked, claim scoped, prefix boundary ----------
E=$TMP/home; mkdir -p "$E/alice" "$E/alice2" "$E/bin" "$E/proc"
cat > "$E/bin/systemctl" <<EOF
#!/usr/bin/env bash
printf 'User=carol\nGroup=carol\nActiveState=active\nWorkingDirectory=$E/alice2\n'
EOF
cat > "$E/bin/docker" <<'EOS'
#!/usr/bin/env bash
exit 0
EOS
cat > "$E/bin/journalctl" <<'EOS'
#!/usr/bin/env bash
echo "svc: permission denied token=JournalCanary-6789"
EOS
cat > "$E/bin/getent" <<'EOS'
#!/usr/bin/env bash
case "$1" in
  group) echo "alice:x:1000:";;
  passwd) printf 'alice:x:1000:1000::/home/alice:/bin/bash\nbob:x:1001:1000::/home/bob:/bin/bash\ncarol:x:1002:1002::/home/carol:/bin/bash\n';;
esac
EOS
chmod +x "$E/bin/"*
configure "$HERE/rootread_home_access_check.sh" "$E/run.sh" \
  "HOME_DIR=$E/alice" "HOME_USER=alice" "HOME_UID=1000" "HOME_GROUP=alice" \
  "UNITS=svc" "PROC_ROOT=$E/proc"
PATH="$E/bin:$PATH" bash "$E/run.sh" > "$E/out" 2>&1; rc=$?
check "home sibling workdir is not a blocker" test "$rc" -eq 0
check "home journal canary not printed" not_contains "$E/out" "JournalCanary-6789"
check "home journal count reported" contains "$E/out" "permission_denied_since_change=1"
check "home claim scoped" contains "$E/out" "checked scope"
check "home no overbroad claim" not_contains "$E/out" "no non-owner user needs it"
# Exact home reference without trailing slash (B-R05) is still a blocker.
E2=$TMP/home-exact; mkdir -p "$E2/bin"
cp "$E/bin/docker" "$E/bin/journalctl" "$E/bin/getent" "$E2/bin/"
cat > "$E2/bin/systemctl" <<EOF
#!/usr/bin/env bash
printf 'User=carol\\nGroup=carol\\nActiveState=active\\nWorkingDirectory=/other\\nExecStart={ path=/bin/x ; argv[]=/bin/x $E/alice ; }\\n'
EOF
chmod +x "$E2/bin/"*
configure "$HERE/rootread_home_access_check.sh" "$E2/run.sh" \
  "HOME_DIR=$E/alice" "HOME_USER=alice" "HOME_UID=1000" "HOME_GROUP=alice" \
  "UNITS=svc" "PROC_ROOT=$E/proc"
PATH="$E2/bin:$PATH" bash "$E2/run.sh" > "$E2/out" 2>&1; rc=$?
check "home exact reference blocks" test "$rc" -ne 0
check "home exact reference reported" contains "$E2/out" "references_home"

# ---------- receipt scan: multiline/quoted masking, missing job, checksum line ----------
F=$TMP/receipts; mkdir -p "$F/store"
cat > "$F/store/job1.sh" <<'EOF'
#!/usr/bin/env bash
password="ReceiptCanary
second line canary"
sha256=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa password=ChecksumCanary-111
-----BEGIN PRIVATE KEY-----
ShortCanary
-----END PRIVATE KEY-----
echo done
EOF
# Evidence output: masking must see the whole file before FACT filtering,
# or a multiline secret whose continuation starts with FACT leaks (B-R03).
cat > "$F/store/job1.evidence" <<'EOF'
FACT normal=ok
password="start
FACT EvidenceCanary-777"
RESULT done
EOF
configure "$HERE/rootread_receipt_secret_scan.sh" "$F/run.sh" \
  "DIRS=$F/store" "JOBS=job1 jobMissing"
bash "$F/run.sh" > "$F/out" 2>&1; rc=$?
check "receipt missing job fails" test "$rc" -ne 0
check "receipt multiline canary masked" not_contains "$F/out" "ReceiptCanary"
check "receipt multiline second line masked" not_contains "$F/out" "second line canary"
check "receipt PEM body masked" not_contains "$F/out" "ShortCanary"
check "receipt checksum-line secret masked" not_contains "$F/out" "ChecksumCanary-111"
check "receipt checksum-line secret still scanned" contains "$F/out" "class=keyvalue"
# Clean single job succeeds.
configure "$HERE/rootread_receipt_secret_scan.sh" "$F/run2.sh" \
  "DIRS=$F/store" "JOBS=job1"
bash "$F/run2.sh" > "$F/out2" 2>&1; rc=$?
check "receipt found job exit 0" test "$rc" -eq 0
check "receipt evidence multiline canary masked" not_contains "$F/out2" "EvidenceCanary"
check "receipt evidence normal FACT kept" contains "$F/out2" "FACT normal=ok"
# Exact job only (B-R04): job10 must not satisfy a request for job1.
F2=$TMP/receipts-substring; mkdir -p "$F2/store"
printf 'echo clean\n' > "$F2/store/job10.sh"
printf 'echo clean\n' > "$F2/store/xjob1.sh"
configure "$HERE/rootread_receipt_secret_scan.sh" "$F2/run.sh" \
  "DIRS=$F2/store" "JOBS=job1"
bash "$F2/run.sh" > "$F2/out" 2>&1; rc=$?
check "receipt substring job does not count" test "$rc" -ne 0
check "receipt substring job reported missing" contains "$F2/out" "stored_files=none"
# Unreadable directory is incomplete, never silently ignored (B-R04).
# Root bypasses permission bits, so this probe only bites non-root.
F3=$TMP/receipts-unreadable; mkdir -p "$F3/store/sub"
printf 'echo clean\n' > "$F3/store/job1.sh"
printf 'echo clean\n' > "$F3/store/sub/job1.sh"
chmod 000 "$F3/store/sub"
configure "$HERE/rootread_receipt_secret_scan.sh" "$F3/run.sh" \
  "DIRS=$F3/store" "JOBS=job1"
bash "$F3/run.sh" > "$F3/out" 2>&1; rc=$?
chmod 755 "$F3/store/sub"
if [ "$(id -u)" -eq 0 ]; then
  pass "receipt unreadable dir probe skipped as root"
else
  check "receipt unreadable dir is incomplete" test "$rc" -ne 0
  check "receipt unreadable dir marked" contains "$F3/out" "INCOMPLETE"
fi

# ---------- stale secret copies: generic backup dir, missing root, no false claim ----------
G=$TMP/stale; mkdir -p "$G/app/backups" "$G/bin" "$G/proc"
printf 'API_KEY=live-value\n' > "$G/app/.env"
printf 'API_KEY=StaleCanary-222\n' > "$G/app/.env.bak"
printf 'API_KEY=StaleCanary-333\n' > "$G/app/backups/.env"
printf 'open(".env.bak")\n' > "$G/app/main.py"
: > "$G/crontab"
cat > "$G/bin/systemctl" <<'EOS'
#!/usr/bin/env bash
exit 0
EOS
chmod +x "$G/bin/systemctl"
configure "$HERE/rootread_stale_secret_copies.sh" "$G/run.sh" \
  "ROOTS=$G/app" "NOT_APP_FOLDERS=" "CRON_PATHS=$G/crontab" "PROC_ROOT=$G/proc"
PATH="$G/bin:$PATH" bash "$G/run.sh" > "$G/out" 2>&1; rc=$?
check "stale exit 0" test "$rc" -eq 0
check "stale generic backup dir found" contains "$G/out" "backup_copies_found=2"
check "stale canaries not printed" not_contains "$G/out" "StaleCanary"
check "stale referenced copy detected" contains "$G/out" "app_code_name"
check "stale no unreferenced claim" not_contains "$G/out" "unreferenced="
check "stale scoped classification" contains "$G/out" "no_reference_found_in_checked_scope=1"
configure "$HERE/rootread_stale_secret_copies.sh" "$G/run2.sh" \
  "ROOTS=$G/app $G/missing-root" "NOT_APP_FOLDERS=" "CRON_PATHS=$G/crontab" "PROC_ROOT=$G/proc"
PATH="$G/bin:$PATH" bash "$G/run2.sh" > "$G/out2" 2>&1; rc=$?
check "stale missing root is incomplete" test "$rc" -ne 0
check "stale missing root marked" contains "$G/out2" "INCOMPLETE"
# Failed fd inspection is incomplete, never ignored (B-R06): an fd entry
# that cannot be readlinked (here: not a symlink) must not pass silently.
mkdir -p "$G/badproc/999/fd"
printf 'x\n' > "$G/badproc/999/fd/3"
configure "$HERE/rootread_stale_secret_copies.sh" "$G/run3.sh" \
  "ROOTS=$G/app" "NOT_APP_FOLDERS=" "CRON_PATHS=$G/crontab" "PROC_ROOT=$G/badproc"
PATH="$G/bin:$PATH" bash "$G/run3.sh" > "$G/out3" 2>&1; rc=$?
check "stale fd inspection failure is incomplete" test "$rc" -ne 0
check "stale fd inspection failure marked" contains "$G/out3" "proc_fd"
# Unreadable folder in a root is incomplete (non-root probe; root bypasses).
G2=$TMP/stale-unreadable; mkdir -p "$G2/app/secret-dir"
printf 'API_KEY=StaleCanary-000\n' > "$G2/app/secret-dir/.env.bak"
chmod 000 "$G2/app/secret-dir"
configure "$HERE/rootread_stale_secret_copies.sh" "$G2/run.sh" \
  "ROOTS=$G2/app" "NOT_APP_FOLDERS=" "CRON_PATHS=$G/crontab" "PROC_ROOT=$G/proc"
PATH="$G/bin:$PATH" bash "$G2/run.sh" > "$G2/out" 2>&1; rc=$?
chmod 755 "$G2/app/secret-dir"
if [ "$(id -u)" -eq 0 ]; then
  pass "stale unreadable dir probe skipped as root"
else
  check "stale unreadable dir is incomplete" test "$rc" -ne 0
  check "stale unreadable dir marked" contains "$G2/out" "INCOMPLETE"
fi

echo "fixture failures=$failures"
[ "$failures" -eq 0 ]
