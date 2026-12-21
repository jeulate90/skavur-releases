#!/usr/bin/env bash
# lane: build
# Fix integrity FAIL "unit file is missing: Delegate=yes".
# Delegate=yes was added in 1.7.1 (commit d905c95, "timeout containment").
# This server's unit predates it, and upgrading the binary does not rewrite
# the unit. Without it, build jobs are not placed in their own cgroup, so a
# job that hits the time limit cannot be proven fully killed.
# Change: add the one missing line, exactly as init_apply.go writes it.
# Backup first. The service restart is scheduled 30 s AFTER this job ends
# (a restart now would kill this job), with an automatic rollback if the
# service does not come back. Prints no secrets.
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
mkdir -p "$BK" && chmod 700 "$BK" && cp -a "$UNIT" "$BK/skavur.service" || { echo "FACT ERROR backup failed"; exit 1; }
echo "FACT backup=${BK}/skavur.service sha256=$(sha256sum "$BK/skavur.service" | cut -d' ' -f1)"

# --- Change: insert the line after ProtectKernelTunables=true ---------------
tmp="$(mktemp /etc/systemd/system/.skavur.service.XXXXXX)" || { echo "FACT ERROR mktemp"; exit 1; }
awk '{print} $0=="ProtectKernelTunables=true"{print "Delegate=yes"}' "$UNIT" > "$tmp"
# Prove the only difference is that one added line.
added="$(diff "$UNIT" "$tmp" | grep -c '^>' || true)"; removed="$(diff "$UNIT" "$tmp" | grep -c '^<' || true)"
if [ "$added" != "1" ] || [ "$removed" != "0" ] || ! diff "$UNIT" "$tmp" | grep -qx '> Delegate=yes'; then
  rm -f "$tmp"; echo "FACT ERROR diff is not exactly one added Delegate=yes line (added=${added} removed=${removed})"; exit 1
fi
chmod 0644 "$tmp"
mv -f "$tmp" "$UNIT"
echo "FACT after unit_sha256=$(sha256sum "$UNIT" | cut -d' ' -f1)"
echo "FACT diff: $(diff "$BK/skavur.service" "$UNIT" | grep '^>' | tr '\n' ' ')"
systemctl daemon-reload || { cp -a "$BK/skavur.service" "$UNIT"; systemctl daemon-reload; echo "FACT ERROR daemon-reload failed; unit restored"; exit 1; }
echo "FACT after live_delegate=$(systemctl show -p Delegate --value skavur 2>/dev/null) (takes effect at restart)"

# --- Schedule restart with automatic rollback (runs after this job) --------
cat > "$BK/restart.sh" <<EOF
#!/bin/bash
# Restart skavur so Delegate=yes takes effect. If it does not come back
# active within 20 s, restore the backup unit and restart again.
systemctl restart skavur
for i in \$(seq 1 20); do systemctl is-active --quiet skavur && { echo "restart ok"; exit 0; }; sleep 1; done
echo "restart failed: rolling back"
cp -a "${BK}/skavur.service" "${UNIT}"
systemctl daemon-reload
systemctl restart skavur
EOF
chmod 700 "$BK/restart.sh"
if systemd-run --unit="$RU" --on-active=30s --description="Skavur restart for Delegate=yes" /bin/bash "$BK/restart.sh" >/dev/null 2>&1; then
  echo "FACT restart_scheduled=${RU} in 30s (rollback built in; log: journalctl -u ${RU})"
else
  cp -a "$BK/skavur.service" "$UNIT"; systemctl daemon-reload
  echo "FACT ERROR could not schedule restart; unit restored"; exit 1
fi

echo "FACT next=wait 1 minute before the next Skavur command, then apply build_skavur_cgroup_rw.sh: Delegate=yes alone does not enable containment (see docs/KNOWN_ISSUES_1.7.2.md)"
echo "CARD: skavur.service gets Delegate=yes (1.7.1 containment fix was missing on this server) | proof: one-line diff, daemon-reload ok, restart scheduled with auto-rollback | rollback: restore ${BK}/skavur.service, daemon-reload, restart skavur via Skavur script"
exit 0
