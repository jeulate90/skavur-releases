#!/usr/bin/env bash
# lane: build
# Fix integrity FAIL "unit file is missing: Delegate=yes".
# Delegate=yes was added in 1.7.1 (commit d905c95, "timeout containment").
# This server's unit predates it, and upgrading the binary does not rewrite
# the unit. Without it, build jobs are not placed in their own cgroup, so a
# job that hits the time limit cannot be proven fully killed.
# Change: add the one missing line, exactly as init_apply.go writes it.
# Backup first, enforced and verified before any change. The service restart
# is scheduled 30 s AFTER this job ends (a restart now would kill this job):
# scheduling is NOT verified completion. The helper rolls back if the service
# does not come back, reporting rollback verified or FAILED. Prints no secrets.
set -u

UNIT="/etc/systemd/system/skavur.service"
TS="$(date +%Y%m%dT%H%M%S)"
BK="/var/lib/skavur-mitigations/unit-backup-${TS}"
RU="skavur-delegate-restart-${TS}"   # not "run-*": the D-01 drop-in must not apply

echo "FACT fix=unit_delegate script=build_skavur_unit_delegate ts=${TS}"
[ "$(id -u)" = "0" ] || { echo "FACT ERROR not root"; exit 1; }

# --- Recon -----------------------------------------------------------------
[ -f "$UNIT" ] || { echo "FACT ERROR ${UNIT} missing"; exit 1; }
if grep -qxF 'Delegate=yes' "$UNIT"; then
  echo "FACT unit already has Delegate=yes: nothing to do"; exit 0
fi
grep -qxF 'ProtectKernelTunables=true' "$UNIT" || { echo "FACT ERROR anchor line ProtectKernelTunables=true not found; refusing to guess"; exit 1; }
if [ -f /sys/fs/cgroup/cgroup.controllers ]; then echo "FACT cgroup=v2 (Delegate takes effect)"
else echo "FACT ERROR cgroup v2 not present: Delegate would not enable containment here"; exit 1; fi
echo "FACT before unit_sha256=$(sha256sum "$UNIT" | cut -d' ' -f1)"
echo "FACT before live_delegate=$(systemctl show -p Delegate --value skavur 2>/dev/null)"
echo "FACT before this_job_cgroup=$(cut -d: -f3 /proc/self/cgroup | head -1)"
echo "FACT before service_since=\"$(systemctl show -p ActiveEnterTimestamp --value skavur)\""

# --- Backup ----------------------------------------------------------------
mkdir -p "$BK" && chmod 700 "$BK" && cp -a "$UNIT" "$BK/skavur.service" || { echo "FACT ERROR backup failed; nothing changed"; exit 1; }
cmp -s "$UNIT" "$BK/skavur.service" || { echo "FACT ERROR backup verification failed; nothing changed"; exit 1; }
echo "FACT backup=${BK}/skavur.service verified=byte-identical sha256=$(sha256sum "$BK/skavur.service" | cut -d' ' -f1)"

# --- Change: insert the line after ProtectKernelTunables=true ---------------
tmp="$(mktemp /etc/systemd/system/.skavur.service.XXXXXX)" || { echo "FACT ERROR mktemp"; exit 1; }
awk '{print} $0=="ProtectKernelTunables=true"{print "Delegate=yes"}' "$UNIT" > "$tmp" || { rm -f "$tmp"; echo "FACT ERROR unit rewrite failed; nothing changed"; exit 1; }
# Prove the only difference is that one added line.
added="$(diff "$UNIT" "$tmp" | grep -c '^>' || true)"; removed="$(diff "$UNIT" "$tmp" | grep -c '^<' || true)"
if [ "$added" != "1" ] || [ "$removed" != "0" ] || ! diff "$UNIT" "$tmp" | grep -qx '> Delegate=yes'; then
  rm -f "$tmp"; echo "FACT ERROR diff is not exactly one added Delegate=yes line (added=${added} removed=${removed})"; exit 1
fi
chmod 0644 "$tmp" || { rm -f "$tmp"; echo "FACT ERROR chmod failed; nothing changed"; exit 1; }
mv -f "$tmp" "$UNIT" || { rm -f "$tmp"; echo "FACT ERROR unit replace failed"; exit 1; }
echo "FACT after unit_sha256=$(sha256sum "$UNIT" | cut -d' ' -f1)"
echo "FACT diff: $(diff "$BK/skavur.service" "$UNIT" | grep '^>' | tr '\n' ' ')"
if ! systemctl daemon-reload; then
  if cp -a "$BK/skavur.service" "$UNIT" && cmp -s "$BK/skavur.service" "$UNIT" && systemctl daemon-reload; then
    echo "FACT ERROR daemon-reload failed; unit restoration verified"
  else
    echo "FACT ERROR daemon-reload failed; unit restoration FAILED, manual recovery from ${BK} required"
  fi
  exit 1
fi
echo "FACT after live_delegate=$(systemctl show -p Delegate --value skavur 2>/dev/null) (takes effect at restart)"

# --- Schedule restart with automatic rollback (runs after this job) --------
cat > "$BK/restart.sh" <<EOF
#!/bin/bash
# Restart skavur so Delegate=yes takes effect. If it does not come back
# active within 20 s, restore the backup unit and restart again.
systemctl restart skavur
for i in \$(seq 1 20); do
  if systemctl is-active --quiet skavur && [ "\$(systemctl show -p Delegate --value skavur)" = "yes" ]; then echo "restart verified: service active, Delegate=yes live"; exit 0; fi
  sleep 1
done
echo "restart not verified: rolling back"
ok=1
cp -a "${BK}/skavur.service" "${UNIT}" || ok=0
cmp -s "${BK}/skavur.service" "${UNIT}" || ok=0
systemctl daemon-reload || ok=0
systemctl restart skavur || ok=0
active=0
for i in \$(seq 1 20); do systemctl is-active --quiet skavur && { active=1; break; }; sleep 1; done
[ "\$active" = 1 ] || ok=0
if [ "\$ok" = 1 ]; then echo "rollback verified: backup unit restored byte-identical, daemon-reload ok, service active"; else echo "rollback FAILED: restoration NOT verified; manual recovery from ${BK} required"; fi
exit 1
EOF
chmod 700 "$BK/restart.sh" && bash -n "$BK/restart.sh" || {
  if cp -a "$BK/skavur.service" "$UNIT" && cmp -s "$BK/skavur.service" "$UNIT" && systemctl daemon-reload; then
    echo "FACT ERROR restart helper invalid; unit restoration verified"
  else
    echo "FACT ERROR restart helper invalid; unit restoration FAILED, manual recovery from ${BK} required"
  fi
  exit 1
}
if systemd-run --unit="$RU" --on-active=30s --description="Skavur restart for Delegate=yes" /bin/bash "$BK/restart.sh" >/dev/null 2>&1; then
  echo "FACT restart_scheduled=${RU} in 30s scheduled_only=not_verified_completion (helper verifies restart or rolls back; log: journalctl -u ${RU})"
else
  if cp -a "$BK/skavur.service" "$UNIT" && cmp -s "$BK/skavur.service" "$UNIT" && systemctl daemon-reload; then
    echo "FACT ERROR could not schedule restart; unit restoration verified"
  else
    echo "FACT ERROR could not schedule restart; unit restoration FAILED, manual recovery from ${BK} required"
  fi
  exit 1
fi

echo "FACT next=wait 1 minute before the next Skavur command, then apply build_skavur_cgroup_rw.sh: Delegate=yes alone does not enable containment (see docs/KNOWN_ISSUES_1.7.2.md)"
echo "CARD: Delegate=yes mitigation scheduled, NOT yet verified: unit updated and restart helper scheduled | proof so far: backup verified byte-identical, one-line diff, daemon-reload ok, restart scheduled only | verified completion requires: helper log shows service active with Delegate=yes live | rollback: helper restores backup and reports verified or FAILED; manual rollback is restore ${BK}/skavur.service, daemon-reload, restart skavur via Skavur script"
exit 0
