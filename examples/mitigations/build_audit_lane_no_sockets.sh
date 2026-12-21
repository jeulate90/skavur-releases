#!/usr/bin/env bash
# lane: build
# Fix D-01 on the running v1.7.2 server, without a new binary.
# The audit lane runs as a transient systemd service (run-*.service). This
# adds one drop-in for transient services so they cannot open any socket:
# no host log writes, no D-Bus, no resolver, no tailscaled, no database.
# Builds are NOT affected: they do not run through systemd-run.
# Contract: one bounded change, backup first, self-test, automatic rollback
# if the self-test fails. No reboot. Prints no secrets.
set -u

DIR="/etc/systemd/system/run-.service.d"
FILE="${DIR}/50-skavur-audit-no-sockets.conf"
TS="$(date +%Y%m%dT%H%M%S)"
BK="/var/lib/skavur-mitigations/dropin-backup-${TS}"
ID="$(date +%s)-$$-${RANDOM}"
TAG="skavur-dropin-selftest"

echo "FACT fix=D-01 script=build_audit_lane_no_sockets id=${ID}"
[ "$(id -u)" = "0" ] || { echo "FACT ERROR not root"; exit 1; }

# --- Recon -----------------------------------------------------------------
VER="$(systemctl --version 2>/dev/null | awk 'NR==1{print $2}')"
case "$VER" in ''|*[!0-9]*) echo "FACT ERROR cannot read systemd version"; exit 1;; esac
if [ "$VER" -ge 249 ]; then VALUE="none"; else VALUE="AF_INET"; fi
echo "FACT systemd_version=${VER} restrict_value=${VALUE}"
echo "FACT skavur_service=$(systemctl is-active skavur 2>/dev/null || echo unknown)"

# Who else starts transient services? (program names only, last 30 days)
others="$(timeout 60 journalctl _PID=1 --since -30d -o cat --no-pager 2>/dev/null \
  | grep -E '^Started run-[a-z0-9]+\.service' \
  | sed -E 's/^Started run-[a-z0-9]+\.service( - )?//' \
  | awk '{print $1}' | xargs -r -n1 basename 2>/dev/null | sort | uniq -c | sort -rn | head -10)"
if [ -n "$others" ]; then
  printf '%s\n' "$others" | sed 's/^ */FACT transient_service_program: /'
else
  echo "FACT transient_service_program: none recorded in 30 days"
fi
echo "FACT note=any transient service other than bash -s above will also lose socket access"

# --- Backup ----------------------------------------------------------------
mkdir -p "$BK" && chmod 700 "$BK" || { echo "FACT ERROR backup directory failed; nothing changed"; exit 1; }
if [ -e "$FILE" ]; then
  cp -a "$FILE" "$BK/" || { echo "FACT ERROR backup copy failed; nothing changed"; exit 1; }
  cmp -s "$FILE" "$BK/$(basename "$FILE")" || { echo "FACT ERROR backup verification failed; nothing changed"; exit 1; }
  echo "FACT backup=${BK}/$(basename "$FILE") verified=byte-identical"
  HAD_FILE=1
else
  [ ! -e "$BK/$(basename "$FILE")" ] || { echo "FACT ERROR unexpected backup file present; nothing changed"; exit 1; }
  echo "FACT backup=none needed (no previous drop-in) dir=${BK}"
  HAD_FILE=0
fi
if [ -d "$DIR" ]; then
  echo "FACT before: drop-ins in ${DIR}: $(ls -1 "$DIR" 2>/dev/null | tr '\n' ' ')"
else
  echo "FACT before: ${DIR} absent"
fi

rollback() {
  echo "FACT ROLLBACK starting: $1"
  ok=1
  if [ "$HAD_FILE" = 1 ]; then
    cp -a "$BK/$(basename "$FILE")" "$FILE" || ok=0
    cmp -s "$BK/$(basename "$FILE")" "$FILE" || ok=0
  else
    rm -f "$FILE" || ok=0
    [ ! -e "$FILE" ] || ok=0
    rmdir "$DIR" 2>/dev/null || true
  fi
  systemctl daemon-reload || ok=0
  if [ "$ok" = 1 ]; then
    echo "FACT ROLLBACK verified: drop-in restored to previous state and daemon-reload succeeded"
  else
    echo "FACT ROLLBACK FAILED: previous state NOT verified; manual recovery from ${BK} required"
  fi
  exit 1
}

# --- Change ----------------------------------------------------------------
mkdir -p "$DIR" || rollback "cannot create drop-in directory"
tmp="$(mktemp "${DIR}/.skavur.XXXXXX")" || { echo "FACT ERROR mktemp"; exit 1; }
cat > "$tmp" <<EOF || rollback "write failed"
# Skavur D-01 fix ($(date -u +%Y-%m-%dT%H:%M:%SZ)): the audit lane runs as a
# transient service. No sockets at all, so an audit cannot write to the host
# through system sockets. Remove this file and run daemon-reload to undo.
[Service]
RestrictAddressFamilies=${VALUE}
EOF
chmod 0644 "$tmp" && mv -f "$tmp" "$FILE" || rollback "write failed"
echo "FACT wrote ${FILE} sha256=$(sha256sum "$FILE" | cut -d' ' -f1)"
systemctl daemon-reload || rollback "daemon-reload failed"
echo "FACT daemon_reload=ok"

# --- Self-test: same kind of unit the audit lane uses ----------------------
selftest="$(timeout 60 systemd-run --wait --pipe --quiet --collect \
  -p User=nobody -p PrivateNetwork=true -p ProtectSystem=strict \
  -p NoNewPrivileges=true /bin/bash -s 2>&1 <<EOF
ls /etc >/dev/null 2>&1 && echo "read_ok"
logger -t ${TAG} "selftest id=${ID}" 2>/dev/null && echo "logger_rc=0" || echo "logger_rc=fail"
if command -v python3 >/dev/null 2>&1; then
python3 -I - <<'PY'
import socket, errno
for p, k in (("/run/systemd/journal/socket", socket.SOCK_DGRAM),
             ("/run/dbus/system_bus_socket", socket.SOCK_STREAM),
             ("/run/tailscale/tailscaled.sock", socket.SOCK_STREAM)):
    try:
        s = socket.socket(socket.AF_UNIX, k)
    except OSError as e:
        print("socket " + p + " create=" + errno.errorcode.get(e.errno, str(e.errno)))
        continue
    try:
        s.connect(p); print("socket " + p + " connect=OK")
    except OSError as e:
        print("socket " + p + " connect=" + errno.errorcode.get(e.errno, str(e.errno)))
    finally:
        s.close()
PY
else
echo "python3=absent"
fi
EOF
)"
printf '%s\n' "$selftest" | sed 's/^/FACT selftest: /'

sleep 2
hits="$(timeout 30 journalctl -t "$TAG" --since -10min --no-pager -o cat 2>/dev/null | grep -c -F "id=${ID}" || true)"
echo "FACT selftest_journal_hits=${hits}"

fail=""
printf '%s\n' "$selftest" | grep -q '^read_ok$'            || fail="${fail} normal_read_broken"
# Under the fix, opening a socket must fail at creation. Any "connect=" line
# means a socket was created, whatever the connect result, so the fix is
# not in effect. A missing socket path must not count as a pass.
printf '%s\n' "$selftest" | grep -q 'connect='             && fail="${fail} socket_can_still_be_created"
printf '%s\n' "$selftest" | grep -q 'create=E'             || fail="${fail} socket_refusal_not_shown"
printf '%s\n' "$selftest" | grep -q '^python3=absent$'     && fail="${fail} socket_check_not_run"
[ "${hits:-0}" -eq 0 ]                                      || fail="${fail} log_write_still_lands"

if [ -n "$fail" ]; then
  echo "FACT selftest=FAILED:${fail}"
  rollback "self-test failed"
fi

echo "FACT selftest=PASSED: reading works, socket creation refused, no log line landed"
echo "FACT next=verify end to end with an audit-lane script: socket creation must fail and a logger line must not reach the journal (see docs/KNOWN_ISSUES_1.7.2.md)"
echo "CARD: D-01 fixed on server: audit lane cannot open sockets (drop-in ${FILE}) | proof: self-test read_ok, socket creation refused, journal hits 0 | rollback: remove ${FILE} and daemon-reload via Skavur script"
exit 0
