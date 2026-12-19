#!/usr/bin/env bash
# lane: build
# EXAMPLE: prove the newest gpg backup decrypts and lists (pipe only, nothing to disk, no secret printed)
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
OUTBOX="CHANGE_ME"   # folder with *.gpg backups
PROG="CHANGE_ME"     # the backup program that calls gpg --symmetric
UNIT="CHANGE_ME"     # its systemd unit
# ---- refuse to run until configured ----
for v in OUTBOX PROG UNIT; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# rootread_ restore test: does the newest backup actually decrypt and list?
# Plaintext is streamed gpg -> tar -tz through pipes only: nothing decrypted is written to disk.
# No secret is printed: candidates are reported by path/variable NAME only, values never.
# Side effects: a private temp GNUPGHOME (0700) and its gpg-agent, both removed on exit;
# --no-symkey-cache so no passphrase is cached anywhere.
set -uo pipefail
OUTBOX=${OUTBOX:-}
PROG=${PROG:-}
UNIT=${UNIT:-}
EXPECT_MIN=${EXPECT_MIN:-1000}      # minimum entries a real backup must list
incomplete=0; fact(){ echo "FACT $*"; }; bad(){ echo "FACT $* INCOMPLETE"; incomplete=1; }
TMPG=$(mktemp -d /tmp/skavur-gpgtest.XXXXXX) || { echo "SCRIPT FAILED - no temp dir"; exit 1; }
chmod 700 "$TMPG"
cleanup(){ gpgconf --homedir "$TMPG" --kill gpg-agent >/dev/null 2>&1; rm -rf -- "$TMPG"; }
trap cleanup EXIT
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM

newest=$(ls -1t -- "$OUTBOX"/*.gpg 2>/dev/null | head -n1)
[ -n "$newest" ] && fact "newest=$newest size=$(stat -c %s -- "$newest")" || bad "no_backup"
[ -r "$PROG" ] || bad "program_unreadable=$PROG"

# Environment files of the unit (values stay in memory, never printed)
envfiles=$(systemctl show "$UNIT" -p EnvironmentFiles --value 2>/dev/null | grep -oE '/[^ ]+' || true)
fact "unit_environment_files=[$(echo $envfiles)]"

# gpg lines of the program, masked: keep option names, $VARS and paths; mask quoted literals
gl=$(grep -n -v '^[[:space:]]*#' -- "$PROG" 2>/dev/null | grep -E '(^|[^[:alnum:]_])gpg[[:space:]]' || true)
printf '%s\n' "$gl" | grep . | sed -E "s/'[^']*'/'<masked>'/g; s/\"([^\"\$]*)\"/\"<masked>\"/g; s/<<<[^ ;|]+/<<<<masked>/g; s/(--passphrase)([ =])[^ ;|\$\"]+/\1\2<masked>/g" | cut -c1-200 | sed 's/^/GPGLINE /'

# Candidate passphrase sources (resolved in memory; reported by name/path only)
vars=$(printf '%s\n' "$gl" | grep -oE -- '--passphrase(-file|-fd)?[^|;]*' | grep -oE '\$\{?[A-Za-z_][A-Za-z0-9_]*' | tr -d '${' | sort -u)
paths=$(printf '%s\n' "$gl" | grep -oE -- '--passphrase-file[ =]+[^ ;|]+' | sed -E 's/--passphrase-file[ =]+//; s/["'"'"']//g' | grep '^/' || true)
paths="$paths $(printf '%s\n' "$gl" | grep -oE '[0-9]<[[:space:]]*["'"'"']?/[^ "'"'"';|]+' | sed -E 's/^[0-9]<[[:space:]]*["'"'"']?//' || true)"
fact "passphrase_option_vars=[$(echo $vars)]"
cand_files=""; cand_vals=0
for v in $vars; do
  # assignment in the program itself: VAR=/path or VAR="/path"
  p=$(grep -E "^[[:space:]]*(export[[:space:]]+|readonly[[:space:]]+)?$v=" -- "$PROG" | tail -n1 | sed -E "s/^[^=]*=//; s/[\"']//g; s/[[:space:]].*//")
  case "$p" in /*) paths="$paths $p"; fact "var=$v source=program kind=path";; esac
  for e in $envfiles; do
    [ -r "${e#-}" ] || continue
    if grep -qE "^[[:space:]]*$v=" "${e#-}"; then
      val=$(grep -E "^[[:space:]]*$v=" "${e#-}" | tail -n1 | sed -E "s/^[^=]*=//; s/^[\"']//; s/[\"']$//")
      case "$val" in /*) paths="$paths $val"; fact "var=$v source=$e kind=path";;
                     *) cand_vals=$((cand_vals+1)); eval "CANDVAL_$cand_vals=\$val"; fact "var=$v source=$e kind=value (not printed)";; esac
    fi
  done
done
for p in $paths; do
  [ -f "$p" ] || { fact "candidate_path=$p exists=no"; continue; }
  fact "candidate_path=$p $(stat -c 'owner=%U:%G mode=%a size=%s' -- "$p")"
  [ "$(stat -c %s -- "$p")" -le 4096 ] && cand_files="$cand_files $p"
done

# Restore test: decrypt -> tar -tz, count entries; first candidate that works wins
try(){ # $1=label; passphrase on fd 3. Exit codes captured inside the same subshell as the pipeline.
  local out n g r
  out=$(timeout 600 gpg --homedir "$TMPG" --batch --no-tty --quiet --pinentry-mode loopback --no-symkey-cache \
          --passphrase-fd 3 --decrypt -- "$newest" 2>/dev/null | tar -tzf - 2>/dev/null | wc -l; echo "${PIPESTATUS[0]} ${PIPESTATUS[1]}")
  n=$(printf '%s\n' "$out" | sed -n 1p | tr -d ' '); read -r g r <<< "$(printf '%s\n' "$out" | sed -n 2p)"
  fact "attempt=$1 gpg_rc=${g:-?} tar_rc=${r:-?} entries=${n:-0}"
  [ "${g:-1}" -eq 0 ] && [ "${r:-1}" -eq 0 ] && [ "${n:-0}" -ge "$EXPECT_MIN" ] && return 0
  return 1
}
ok=no
if [ -n "$newest" ]; then
  for p in $cand_files; do try "file:$p" 3<"$p" && { ok=yes; break; }; done
  if [ "$ok" = no ]; then i=1; while [ "$i" -le "$cand_vals" ]; do
    eval "v=\$CANDVAL_$i"; try "envvalue:#$i" 3< <(printf '%s' "$v") && { ok=yes; break; }; i=$((i+1)); done; fi
fi
unset v; i=1; while [ "$i" -le "$cand_vals" ]; do unset "CANDVAL_$i"; i=$((i+1)); done
fact "decryptable=$ok"
[ "$ok" = yes ] || bad "restore_test_not_proven (no candidate source decrypted the newest backup; see GPGLINE/candidate facts)"

echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
[ "$incomplete" -eq 0 ] && echo "SCRIPT RAN CORRECTLY - newest backup decrypts and lists, nothing written to disk" || { echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; }
