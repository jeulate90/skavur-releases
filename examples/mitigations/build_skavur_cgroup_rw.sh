#!/usr/bin/env bash
# lane: build
# Fix D-02 on this server: the installed unit contains
# ProtectControlGroups=true, which mounts the cgroup tree read-only inside
# skavur.service, so 1.7.2 cannot create its
# skavur-job-* group and timeout containment silently falls back (CHECK).
# Proven on a reference server: cgroup2 mounted ro inside the runner, service cgroup not writable.
# Change: one drop-in for skavur.service that makes the runner's own
# cgroup subtree writable. ProtectKernelTunables=yes stays on.
# Backup first. Restart is scheduled 30 s after this job ends; the helper
# then proves the subtree is writable inside the runner's mount namespace
# and rolls back automatically if not. Prints no secrets.
set -u

DIR="/etc/systemd/system/skavur.service.d"
FILE="${DIR}/50-skavur-cgroup-rw.conf"
TS="$(date +%Y%m%dT%H%M%S)"
BK="/var/lib/skavur-mitigations/cgroup-rw-backup-${TS}"
RU="skavur-cgroup-rw-restart-${TS}"   # not "run-*": the D-01 drop-in must not apply

echo "FACT fix=D-02 script=build_skavur_cgroup_rw ts=${TS}"
[ "$(id -u)" = "0" ] || { echo "FACT ERROR not root"; exit 1; }

# --- Recon (this job runs inside the runner's namespace) --------------------
SUB="$(cut -d: -f3 /proc/self/cgroup | head -1)"
case "$SUB" in /system.slice/skavur.service) ;; *)
  echo "FACT ERROR this job is in ${SUB}, expected /system.slice/skavur.service; refusing to guess"; exit 1;; esac
CGPATH="/sys/fs/cgroup${SUB}"
echo "FACT before cgroup_mount=$(findmnt -no OPTIONS /sys/fs/cgroup | head -1)"
[ -w "$CGPATH" ] && echo "FACT before subtree_writable=yes" || echo "FACT before subtree_writable=NO"
command -v nsenter >/dev/null || { echo "FACT ERROR nsenter missing: the restart helper could not prove the fix"; exit 1; }
if [ -e "$FILE" ]; then echo "FACT ERROR ${FILE} already exists; refusing to overwrite"; exit 1; fi
echo "FACT before service_dropins=$(ls -1 "$DIR" 2>/dev/null | tr '\n' ' ')"

# --- Backup (record of the drop-in folder before) ---------------------------
mkdir -p "$BK" && chmod 700 "$BK"
[ -d "$DIR" ] && cp -a "$DIR" "$BK/skavur.service.d.before" 2>/dev/null
echo "FACT backup=${BK} (drop-in folder before: $([ -d "$DIR" ] && echo saved || echo absent))"

# --- Change -----------------------------------------------------------------
mkdir -p "$DIR"
tmp="$(mktemp "${DIR}/.skavur.XXXXXX")" || { echo "FACT ERROR mktemp"; exit 1; }
cat > "$tmp" <<EOF
# Skavur D-02 fix ($(date -u +%Y-%m-%dT%H:%M:%SZ)): 1.7.2 places each build job
# in its own cgroup under the runner's cgroup, which needs that subtree to be
# writable. ProtectKernelTunables stays on. Remove this file, daemon-reload
# and restart skavur to undo.
[Service]
ProtectControlGroups=no
ReadWritePaths=${CGPATH}
EOF
chmod 0644 "$tmp" && mv -f "$tmp" "$FILE" || { rm -f "$tmp"; echo "FACT ERROR write failed"; exit 1; }
echo "FACT wrote ${FILE} sha256=$(sha256sum "$FILE" | cut -d' ' -f1)"
if ! systemctl daemon-reload; then rm -f "$FILE"; systemctl daemon-reload; echo "FACT ERROR daemon-reload failed; drop-in removed"; exit 1; fi
echo "FACT after unit ProtectControlGroups=$(systemctl show -p ProtectControlGroups --value skavur) ReadWritePaths=$(systemctl show -p ReadWritePaths --value skavur) (take effect at restart)"

# --- Restart helper: restart, prove, or roll back ---------------------------
cat > "$BK/restart.sh" <<EOF
#!/bin/bash
undo() {
  echo "rollback: \$1"
  rm -f "${FILE}"
  systemctl daemon-reload
  systemctl restart skavur
  for i in \$(seq 1 20); do systemctl is-active --quiet skavur && { echo "rolled back, service active"; exit 1; }; sleep 1; done
  echo "rolled back, service NOT active"; exit 1
}
systemctl restart skavur
up=0
for i in \$(seq 1 20); do systemctl is-active --quiet skavur && { up=1; break; }; sleep 1; done
[ "\$up" = 1 ] || undo "service did not come back"
pid="\$(systemctl show -p MainPID --value skavur)"
if nsenter --target "\$pid" --mount -- test -w "${CGPATH}"; then
  echo "result ok: runner cgroup subtree writable in runner namespace (pid \$pid)"
else
  undo "subtree still not writable in runner namespace"
fi
EOF
chmod 700 "$BK/restart.sh"
bash -n "$BK/restart.sh" || { rm -f "$FILE"; systemctl daemon-reload; echo "FACT ERROR helper syntax; drop-in removed"; exit 1; }
if systemd-run --unit="$RU" --on-active=30s --description="Skavur restart for D-02" /bin/bash "$BK/restart.sh" >/dev/null 2>&1; then
  echo "FACT restart_scheduled=${RU} in 30s (proves writability, rolls back if not; log: journalctl -u ${RU})"
else
  rm -f "$FILE"; systemctl daemon-reload
  echo "FACT ERROR could not schedule restart; drop-in removed"; exit 1
fi

echo "FACT next=wait 1 minute before the next Skavur command; verify in any later build script that /proc/self/cgroup ends in /skavur.service/skavur-job-*"
echo "CARD: D-02 fixed on server: runner cgroup subtree writable for job containment (drop-in ${FILE}) | proof: restart helper proves writability in runner namespace, a later build job shows skavur-job-* in /proc/self/cgroup | rollback: remove ${FILE}, daemon-reload, restart skavur via Skavur script"
exit 0
