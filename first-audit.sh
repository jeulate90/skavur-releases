#!/usr/bin/env bash
# First Skavur audit: harmless read-only checks, honest failure.
set -uo pipefail
fail=0
host=$(hostname) || fail=1
echo "hostname: $host"
when=$(date -u +%Y-%m-%dT%H:%M:%SZ) || fail=1
echo "date: $when"
df -h / | tail -1 || fail=1
free -m | head -2 || fail=1
if [ "$fail" -ne 0 ]; then
  echo "RESULT FAILED - first audit check failed"
  exit 1
fi
