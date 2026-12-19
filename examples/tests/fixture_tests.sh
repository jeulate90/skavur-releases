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

echo "fixture failures=$failures"
[ "$failures" -eq 0 ]
