#!/usr/bin/env bash
# lane: audit (read-only, writes no files)
# First Skavur audit: root disk and memory.
set -uo pipefail

incomplete=0
echo "PRECHECK: first-audit time=$(date -u +%FT%TZ)"

used="$(df -P / </dev/null 2>/dev/null | awk 'NR==2 {gsub("%","",$5); print $5}')"
if [[ ! "$used" =~ ^[0-9]+$ ]]; then
  echo "UNKNOWN: root disk usage not readable (source: df -P /)"; incomplete=1
elif [ "$used" -ge 90 ]; then
  echo "CRITICAL: root disk ${used}% full (source: df -P /)"
elif [ "$used" -ge 80 ]; then
  echo "CHECK: root disk ${used}% full (source: df -P /)"
else
  echo "OK: root disk ${used}% full (source: df -P /)"
fi

free_mb="$(awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo 2>/dev/null)"
if [[ "$free_mb" =~ ^[0-9]+$ ]]; then
  echo "OK: ${free_mb} MB of memory available (source: /proc/meminfo)"
else
  echo "UNKNOWN: memory not readable (source: /proc/meminfo)"; incomplete=1
fi

echo "state_mutation_performed=false"
echo "restart_performed=false"
echo "external_send=false"
if [ "$incomplete" -ne 0 ]; then
  echo "SCRIPT FAILED - first audit could not read everything"
  exit 1
fi
echo "SCRIPT RAN CORRECTLY - disk space and memory checked"
