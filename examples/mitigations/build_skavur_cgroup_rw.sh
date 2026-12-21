#!/usr/bin/env bash
# lane: build
# Fix D-02 on this server: the installed unit contains
# ProtectControlGroups=true, which mounts the cgroup tree read-only inside
# skavur.service, so 1.7.2 cannot create its
# skavur-job-* group and timeout containment silently falls back (CHECK).
# Proven on a reference server: cgroup2 mounted ro inside the runner, service cgroup not writable.
# Change: one drop-in for skavur.service that makes the runner's own
# cgroup subtree writable. ProtectKernelTunables=yes stays on.
# Backup first, enforced before any change. Restart is scheduled 30 s after
# this job ends: scheduling is NOT verified completion. The helper then
# proves the subtree is writable inside the runner's mount namespace and
# rolls back if not, reporting rollback verified or FAILED. Prints no secrets.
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
mkdir -p "$BK" && chmod 700 "$BK" || { echo "FACT ERROR backup directory failed; nothing changed"; exit 1; }
if [ -d "$DIR" ]; then
  cp -a "$DIR" "$BK/skavur.service.d.before" || { echo "FACT ERROR backup copy failed; nothing changed"; exit 1; }
  [ -d "$BK/skavur.service.d.before" ] || { echo "FACT ERROR backup verification failed; nothing changed"; exit 1; }
  echo "FACT backup=${BK} verified=drop-in folder saved"
else
  echo "FACT backup=${BK} verified=drop-in folder absent before"
fi

# --- Change -----------------------------------------------------------------
mkdir -p "$DIR" || { echo "FACT ERROR cannot create drop-in directory; nothing changed"; exit 1; }
tmp="$(mktemp "${DIR}/.skavur.XXXXXX")" || { echo "FACT ERROR mktemp"; exit 1; }
cat > "$tmp" <<EOF || { rm -f "$tmp"; echo "FACT ERROR write failed; nothing changed"; exit 1; }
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
if ! systemctl daemon-reload; then
  if rm -f "$FILE" && [ ! -e "$FILE" ] && systemctl daemon-reload; then
    echo "FACT ERROR daemon-reload failed; drop-in removal verified"
  else
    echo "FACT ERROR daemon-reload failed; drop-in removal FAILED, manual recovery required"
  fi
  exit 1
fi
echo "FACT after unit ProtectControlGroups=$(systemctl show -p ProtectControlGroups --value skavur) ReadWritePaths=$(systemctl show -p ReadWritePaths --value skavur) (take effect at restart)"

# --- Restart helper: restart, prove, or roll back ---------------------------
cat > "$BK/restart.sh" <<EOF
#!/bin/bash
undo() {
  echo "rollback: \$1"
  ok=1
  rm -f "${FILE}" || ok=0
  [ ! -e "${FILE}" ] || ok=0
  systemctl daemon-reload || ok=0
  systemctl restart skavur || ok=0
  active=0
  for i in \$(seq 1 20); do systemctl is-active --quiet skavur && { active=1; break; }; sleep 1; done
  [ "\$active" = 1 ] || ok=0
  if [ "\$ok" = 1 ]; then echo "rollback verified: drop-in removed, daemon-reload ok, service active"; else echo "rollback FAILED: removal, reload or service activity NOT verified; manual recovery required"; fi
  exit 1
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
bash -n "$BK/restart.sh" || {
  if rm -f "$FILE" && [ ! -e "$FILE" ] && systemctl daemon-reload; then
    echo "FACT ERROR helper syntax; drop-in removal verified"
  else
    echo "FACT ERROR helper syntax; drop-in removal FAILED, manual recovery required"
  fi
  exit 1
}
if systemd-run --unit="$RU" --on-active=30s --description="Skavur restart for D-02" /bin/bash "$BK/restart.sh" >/dev/null 2>&1; then
  echo "FACT restart_scheduled=${RU} in 30s scheduled_only=not_verified_completion (helper proves writability or rolls back; log: journalctl -u ${RU})"
else
  if rm -f "$FILE" && [ ! -e "$FILE" ] && systemctl daemon-reload; then
    echo "FACT ERROR could not schedule restart; drop-in removal verified"
  else
    echo "FACT ERROR could not schedule restart; drop-in removal FAILED, manual recovery required"
  fi
  exit 1
fi

echo "FACT next=wait 1 minute before the next Skavur command; verify in any later build script that /proc/self/cgroup ends in /skavur.service/skavur-job-*"
echo "CARD: D-02 mitigation scheduled, NOT yet verified: drop-in ${FILE} written and restart helper scheduled | proof so far: backup verified, drop-in written, daemon-reload ok, restart scheduled only | verified completion requires: helper log shows subtree writable in runner namespace and a later build job shows skavur-job-* in /proc/self/cgroup | rollback: helper rolls back and reports verified or FAILED; manual rollback is remove ${FILE}, daemon-reload, restart skavur via Skavur script"
exit 0
