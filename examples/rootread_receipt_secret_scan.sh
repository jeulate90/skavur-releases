#!/usr/bin/env bash
# lane: build
# EXAMPLE: scan stored scripts/outputs of chosen runs for secret-looking values (masked; reports file, line, class only)
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
DIRS="CHANGE_ME"   # where Skavur stores jobs and evidence on this server, space separated
JOBS="CHANGE_ME"   # job ids from skavur history, one per line
# ---- refuse to run until configured ----
for v in DIRS JOBS; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# rootread_ audit: find the stored scripts/outputs of the backup-passphrase, decrypt and
# runs you name, print the scripts MASKED for audit,
# and scan everything stored for secret-looking values. Read-only.
# Nothing secret is printed: every line passes the mask filter first; scan hits report
# file, line number and pattern class only.
set -uo pipefail
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM
incomplete=0; fact(){ echo "FACT $*"; }; bad(){ echo "FACT $* INCOMPLETE"; incomplete=1; }
DIRS=${DIRS:-}
JOBS=${JOBS:-}

# Mask: PEM blocks, key=value for secret-ish names, known token prefixes, Bearer, long opaque strings
mask(){ sed -E \
  -e 's/-----BEGIN [A-Z ]*PRIVATE KEY-----.*/<masked:pem>/' \
  -e 's/(Bearer|Basic|Token)[[:space:]]+[A-Za-z0-9._~+\/=-]+/\1 <masked>/Ig' \
  -e 's/(ghp_|gho_|github_pat_|sk-|xox[abpr]-|AKIA|glpat-)[A-Za-z0-9_-]+/<masked:token>/g' \
  -e 's/eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]*/<masked:jwt>/g' \
  -e 's/((pass(word|phrase)?|passwd|secret|token|api[_-]?key|auth[A-Za-z]*|credential|private[_-]?key)[A-Za-z0-9_]*["'"'"']?[[:space:]]*[:=][[:space:]]*)["'"'"']?[^"'"'"'[:space:],;}<]+/\1<masked>/Ig' \
  -e 's/[A-Za-z0-9+\/_=-]{40,}/<masked:long>/g'; }
# Scan classes (report only): pem, keyvalue, bearer, token_prefix, jwt, long_opaque
scan(){ local f=$1 n
  for c in 'pem:-----BEGIN [A-Z ]*PRIVATE KEY-----' \
           'keyvalue:(pass(word|phrase)?|passwd|secret|token|api[_-]?key|credential)[A-Za-z0-9_]*["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"']?[^"'"'"'[:space:],;}<$]{6,}' \
           'bearer:(Bearer|Basic)[[:space:]]+[A-Za-z0-9._~+/=-]{8,}' \
           'token_prefix:(ghp_|gho_|github_pat_|sk-|xox[abpr]-|AKIA|glpat-)[A-Za-z0-9_-]{8,}' \
           'jwt:eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}' \
           'long_opaque:[A-Za-z0-9+/_=-]{40,}'; do
    n=$(grep -inE -- "${c#*:}" "$f" 2>/dev/null | grep -viE 'sha256|evidence_hash|sig=|<masked' | cut -d: -f1 | tr '\n' ',' ); n=${n%,}
    [ -n "$n" ] && echo "LEAKSCAN file=$f class=${c%%:*} lines=$n"
  done; }

found=0
for j in $JOBS; do
  hits=$(find $DIRS -maxdepth 4 -type f -name "*${j}*" 2>/dev/null | sort)
  if [ -z "$hits" ]; then fact "job=$j stored_files=none"; continue; fi
  for f in $hits; do
    found=$((found+1))
    fact "job=$j file=$f $(stat -c 'owner=%U:%G mode=%a size=%s' -- "$f")"
    scan "$f"
    case "$f" in
      *.sh) echo "----- BEGIN MASKED SCRIPT $(basename "$f") sha256=$(sha256sum "$f" | cut -c1-16)"
            mask < "$f" | cut -c1-220 | nl -ba | sed 's/^/SCRIPT /'
            echo "----- END MASKED SCRIPT";;
      *.sha256|*.mode|*.sig) : ;;
      *)    echo "----- BEGIN MASKED OUTPUT (FACT/RESULT/SCRIPT lines) $(basename "$f")"
            grep -E '^(FACT|RESULT|SCRIPT|PACKET|GPGLINE|state_|restart_|external_)' "$f" | mask | cut -c1-220 | head -n 120 | sed 's/^/OUTPUT /'
            echo "----- END MASKED OUTPUT";;
    esac
  done
done
fact "stored_files_found=$found dirs=[$DIRS]"
[ "$found" -gt 0 ] || bad "no_stored_files (outputs may only exist on the PC: paste them instead)"

echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
[ "$incomplete" -eq 0 ] && echo "SCRIPT RAN CORRECTLY - receipts and scripts audited masked, read-only" || { echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; }
