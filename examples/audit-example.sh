#!/usr/bin/env bash
# lane: audit
# Read-only audit. No secret values. Any unreadable check = failure.
# From 1.8 the audit sandbox blocks host sockets, so service-manager
# and container-runtime status are unreachable there by design; on
# every version, check service status in a rootread_ build-lane
# script instead.
set -uo pipefail
fail=0
echo "== host =="; hostname || fail=1; uptime || fail=1
echo "== memory =="
awk '/^MemAvailable:/ {print "MemAvailable kB:", $2; found=1} END {exit !found}' /proc/meminfo || fail=1
echo "== updates =="
if out=$(apt list --upgradable 2>/dev/null); then
  echo "$out" | grep -c '/' || true
else
  echo "updates unavailable"; fail=1
fi
echo "== disk =="; df -h / | tail -1 || fail=1
echo "== load =="; cat /proc/loadavg || fail=1
echo "== skavur =="
/usr/local/bin/skavur version || fail=1
echo AUDIT_DONE
exit "$fail"
