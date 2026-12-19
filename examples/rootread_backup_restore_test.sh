#!/usr/bin/env bash
# lane: build
# EXAMPLE: decrypt-and-list test of the newest gpg backup (pipe only, nothing to disk, no secret printed)
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
OUTBOX="CHANGE_ME"   # folder with *.gpg backups
PROG="CHANGE_ME"     # the backup program that calls gpg --symmetric
UNIT="CHANGE_ME"     # its systemd unit
# ---- refuse to run until configured ----
for v in OUTBOX PROG UNIT; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# rootread_ decrypt-and-list test: does the newest backup decrypt and list?
# This proves decrypt-and-list only. It does not prove extraction, file
# contents, or a full restore.
# Plaintext is streamed gpg -> tar -tz through pipes only: nothing decrypted
# is written to disk. No secret is printed: program lines are reported by
# line number and allowlisted option names only, never values, quoted,
# flag-shaped, or not.
# Side effects: a private temp GNUPGHOME (0700) and its gpg-agent, both
# removed on exit; --no-symkey-cache so no passphrase is cached anywhere.
set -uo pipefail
EXPECT_MIN=${EXPECT_MIN:-1000}      # minimum entries a real backup must list
incomplete=0; fact(){ echo "FACT $*"; }; bad(){ echo "FACT $* INCOMPLETE"; incomplete=1; }
TMPG=$(mktemp -d /tmp/skavur-gpgtest.XXXXXX) || { echo "SCRIPT FAILED - no temp dir"; exit 1; }
chmod 700 "$TMPG"
cleanup(){ gpgconf --homedir "$TMPG" --kill gpg-agent >/dev/null 2>&1; rm -rf -- "$TMPG"; }
trap cleanup EXIT
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM

newest=""
if [ -d "$OUTBOX" ]; then
  newest=$(find "$OUTBOX" -maxdepth 1 -type f -name '*.gpg' -printf '%T@ %p\n' 2>/dev/null \
           | sort -rn | head -n1 | cut -d' ' -f2-)
else
  bad "outbox_absent=$OUTBOX"
fi
if [ -n "$newest" ]; then fact "newest=$newest size=$(stat -c %s -- "$newest")"; else bad "no_backup"; fi
[ -r "$PROG" ] || bad "program_unreadable=$PROG"

# Environment files of the unit (values stay in memory, never printed).
# A failed unit query is incomplete, never "no environment files".
envfiles=()
if ef=$(systemctl show "$UNIT" -p EnvironmentFiles --value 2>/dev/null); then
  for e in $ef; do envfiles+=("${e#-}" ); done
else
  bad "unit_show_failed=$UNIT"
fi
fact "unit_environment_files=[${envfiles[*]:-}]"

# gpg lines of the program: line numbers and known option names only.
# Values are never printed. Option names are allowlisted, because a
# passphrase value can itself be flag-shaped (--passphrase "--secret"):
# an unknown --word is counted, never named, so it cannot leak here.
gl=""
if [ -r "$PROG" ]; then
  gl=$(grep -n -v '^[[:space:]]*#' -- "$PROG" 2>/dev/null | grep -E '(^|[^[:alnum:]_])gpg[[:space:]]' || true)
fi
known_opts=" batch symmetric decrypt encrypt sign verify armor output homedir passphrase passphrase-file passphrase-fd pinentry-mode no-tty quiet yes force cipher-algo digest-algo compress-algo s2k-mode s2k-digest-algo s2k-count no-symkey-cache recipient default-recipient trust-model always-trust keyring secret-keyring options status-fd logger-fd with-fingerprint list-keys list-secret-keys gen-key quick-gen-key export import delete-keys fingerprint verbose debug-level disable-dirmngr no-options require-secmem "
while IFS= read -r line; do
  [ -n "$line" ] || continue
  ln=${line%%:*}
  opts=""; unknown_opts=0
  for o in $(printf '%s' "$line" | grep -oE -- '--[a-zA-Z][a-zA-Z0-9-]*' | sed 's/^--//' | sort -u); do
    case "$known_opts" in
      *" $o "*) opts="${opts:+$opts }$o";;
      *) unknown_opts=$((unknown_opts+1));;
    esac
  done
  echo "GPGLINE line=$ln options=[$opts] unknown_options=$unknown_opts"
done <<< "$gl"
[ -n "$gl" ] || bad "no_gpg_line_in_program"

# Candidate passphrase sources (resolved in memory; reported by name/path only)
vars=$(printf '%s\n' "$gl" | grep -oE -- '--passphrase(-file|-fd)?[^|;]*' | grep -oE '\$\{?[A-Za-z_][A-Za-z0-9_]*' | tr -d '${' | sort -u)
paths=()
while IFS= read -r p; do [ -n "$p" ] && paths+=("$p"); done < <(
  printf '%s\n' "$gl" | grep -oE -- '--passphrase-file[ =]+[^ ;|]+' | sed -E 's/--passphrase-file[ =]+//; s/["'\'']//g' | grep '^/' || true)
while IFS= read -r p; do [ -n "$p" ] && paths+=("$p"); done < <(
  printf '%s\n' "$gl" | grep -oE '[0-9]<[[:space:]]*["'\'']?/[^ "'\'';|]+' | sed -E 's/^[0-9]<[[:space:]]*["'\'']?//' || true)
fact "passphrase_option_vars=[$(echo $vars)]"
cand_files=(); cand_vals=()
for v in $vars; do
  # assignment in the program itself: VAR=/path or VAR="/path"
  p=$(grep -E "^[[:space:]]*(export[[:space:]]+|readonly[[:space:]]+)?$v=" -- "$PROG" 2>/dev/null | tail -n1 | sed -E "s/^[^=]*=//; s/[\"']//g; s/[[:space:]].*//")
  case "$p" in /*) paths+=("$p"); fact "var=$v source=program kind=path";; esac
  for e in "${envfiles[@]}"; do
    [ -r "$e" ] || { bad "env_file_unreadable=$e"; continue; }
    if grep -qE "^[[:space:]]*$v=" -- "$e"; then
      val=$(grep -E "^[[:space:]]*$v=" -- "$e" | tail -n1 | sed -E "s/^[^=]*=//; s/^[\"']//; s/[\"']$//")
      case "$val" in /*) paths+=("$val"); fact "var=$v source=$e kind=path";;
                     *) cand_vals+=("$val"); fact "var=$v source=$e kind=value (not printed)";; esac
    fi
  done
done
for p in "${paths[@]}"; do
  [ -f "$p" ] || { fact "candidate_path=$p exists=no"; continue; }
  fact "candidate_path=$p $(stat -c 'owner=%U:%G mode=%a size=%s' -- "$p")"
  if [ "$(stat -c %s -- "$p")" -le 4096 ]; then cand_files+=("$p");
  else bad "candidate_path_too_large=$p"; fi
done

# Decrypt-and-list: decrypt -> tar -tz, count entries; first candidate that works wins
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
  for p in "${cand_files[@]}"; do try "file:$p" 3<"$p" && { ok=yes; break; }; done
  if [ "$ok" = no ]; then
    i=0; for v in "${cand_vals[@]}"; do i=$((i+1))
      try "envvalue:#$i" 3< <(printf '%s' "$v") && { ok=yes; break; }; done
  fi
fi
cand_vals=()
fact "decryptable=$ok"
[ "$ok" = yes ] || bad "decrypt_list_not_proven (no candidate source decrypted the newest backup; see GPGLINE/candidate facts)"

echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
[ "$incomplete" -eq 0 ] && echo "SCRIPT RAN CORRECTLY - newest backup decrypt-and-list proven, nothing written to disk; extraction not proven" || { echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; }
