#!/usr/bin/env bash
# lane: build
# EXAMPLE: scan stored scripts/outputs of chosen runs for secret-looking values (masked; reports file, line, class only)
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
DIRS="CHANGE_ME"   # where Skavur stores jobs and evidence on this server, space separated
JOBS="CHANGE_ME"   # exact job ids from skavur history, space separated (stored file stem: <job> or <job>.<ext>)
# ---- refuse to run until configured ----
for v in DIRS JOBS; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# rootread_ audit: print the stored scripts of the runs you name, MASKED,
# and scan everything stored for secret-looking values. Read-only.
# Masking covers PEM blocks (every line), quoted and multiline secret
# values, bearer/basic credentials, URL passwords, known token prefixes,
# JWTs and long opaque strings. Scan hits report file, line and class
# only. A named job with no stored files is incomplete, never success.
set -uo pipefail
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM
incomplete=0; fact(){ echo "FACT $*"; }; bad(){ echo "FACT $* INCOMPLETE"; incomplete=1; }

mask(){ /usr/bin/python3 -I -B -c '
import re,sys
secret = re.compile(r"(?i)(pass(word|phrase)?|passwd|secret|token|api[_-]?key|auth[A-Za-z]*|credential|private[_-]?key)[A-Za-z0-9_]*[\"\x27]?\s*[:=]\s*")
pem = False; quote = None
for raw in sys.stdin:
    line = raw.rstrip("\n")
    if pem:
        print("<masked:pem>")
        if "-----END" in line: pem = False
        continue
    if quote:
        idx = line.find(quote)
        if idx < 0:
            print("<masked:multiline>"); continue
        line = "<masked:multiline>" + line[idx+1:]; quote = None
    if "-----BEGIN" in line and "PRIVATE KEY-----" in line:
        print("<masked:pem>"); pem = True; continue
    m = secret.search(line)
    if m:
        rest = line[m.end():]
        if rest[:1] in ("\"", "\x27"):
            q = rest[0]
            if rest.find(q, 1) < 0: quote = q
        line = line[:m.end()] + "<masked>"
    line = re.sub(r"(?i)\b(Bearer|Basic|Token)\s+\S+", r"\1 <masked>", line)
    line = re.sub(r"(://[^:/@\s]+:)[^@\s]+@", r"\1<masked>@", line)
    line = re.sub(r"(ghp_|gho_|github_pat_|sk-|xox[abpr]-|AKIA|glpat-)[A-Za-z0-9_-]+", "<masked:token>", line)
    line = re.sub(r"eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]*", "<masked:jwt>", line)
    line = re.sub(r"\"[^\"]*\"|\x27[^\x27]*\x27", "<masked:quoted>", line)
    line = re.sub(r"[A-Za-z0-9+/_=-]{40,}", "<masked:long>", line)
    print(line)
'; }

# Scan classes (report only). Known hash/signature fields are stripped by
# value before scanning, so a secret elsewhere on the same line is still
# reported; whole lines are never excluded.
scan(){ local f=$1
  /usr/bin/python3 -I -B - "$f" <<'PY'
import re,sys
path=sys.argv[1]
try: data=open(path,'rb').read().decode('utf-8','replace').splitlines()
except OSError: print(f"LEAKSCAN file={path} class=unreadable lines=0"); sys.exit(1)
classes=[
 ('pem',re.compile(r'-----BEGIN [A-Z ]*PRIVATE KEY-----')),
 ('keyvalue',re.compile(r"(?i)(pass(word|phrase)?|passwd|secret|token|api[_-]?key|credential)[A-Za-z0-9_]*[\"']?\s*[:=]\s*[\"']?[^\s\"',;}<$]{6,}")),
 ('bearer',re.compile(r'(?i)(Bearer|Basic)\s+[A-Za-z0-9._~+/=-]{8,}')),
 ('token_prefix',re.compile(r'(ghp_|gho_|github_pat_|sk-|xox[abpr]-|AKIA|glpat-)[A-Za-z0-9_-]{8,}')),
 ('jwt',re.compile(r'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}')),
 ('long_opaque',re.compile(r'[A-Za-z0-9+/_=-]{40,}')),
]
strip=re.compile(r'(?i)\b(sha256|evidence_hash|sig)=[A-Za-z0-9+/_=-]+')
for name,pat in classes:
    lines=[str(i+1) for i,l in enumerate(data) if pat.search(strip.sub(r'\1=<hash>',l))]
    if lines: print(f"LEAKSCAN file={path} class={name} lines={','.join(lines)}")
PY
}

read -ra DIR_LIST <<< "$DIRS"
for d in "${DIR_LIST[@]}"; do [ -d "$d" ] || bad "dir_absent=$d"; done
found=0
hits_tmp=$(mktemp) || { echo "SCRIPT FAILED - no temp file"; exit 1; }
trap 'rm -f -- "$hits_tmp"' EXIT
for j in $JOBS; do
  case "$j" in *[!A-Za-z0-9._-]*) bad "job=$j invalid_id"; continue;; esac
  # Exact job only: <job> or <job>.<ext>. A substring match would let
  # job10 satisfy a request for job1 and report a missing job as found.
  # A find failure (e.g. unreadable directory) is incomplete, never
  # silently ignored: part of the store was not inspected.
  if ! find "${DIR_LIST[@]}" -maxdepth 4 \( -type f -o -type l \) \
       \( -name "$j" -o -name "$j.*" \) -print0 > "$hits_tmp" 2>/dev/null; then
    bad "job=$j find_failed_unreadable_or_absent_dir"
  fi
  LC_ALL=C sort -z -o "$hits_tmp" "$hits_tmp" 2>/dev/null || bad "job=$j sort_failed"
  mapfile -d '' hits < "$hits_tmp"
  if [ "${#hits[@]}" -eq 0 ]; then bad "job=$j stored_files=none"; continue; fi
  for f in "${hits[@]}"; do
    if [ -L "$f" ]; then bad "job=$j file=$f symlink_not_scanned"; continue; fi
    [ -r "$f" ] || { bad "job=$j file=$f unreadable"; continue; }
    found=$((found+1))
    fact "job=$j file=$f $(stat -c 'owner=%U:%G mode=%a size=%s' -- "$f")"
    scan "$f" || bad "scan_failed=$f"
    case "$f" in
      *.sh) echo "----- BEGIN MASKED SCRIPT $(basename -- "$f") sha256=$(sha256sum -- "$f" | cut -c1-16)"
            mask < "$f" | cut -c1-220 | nl -ba | sed 's/^/SCRIPT /'
            echo "----- END MASKED SCRIPT";;
      *.sha256|*.mode|*.sig) : ;;
      *)    echo "----- BEGIN MASKED OUTPUT (FACT/RESULT/SCRIPT lines) $(basename -- "$f")"
            # Mask the whole file first, then filter. Filtering first
            # loses multiline context: a secret continuation line that
            # starts with FACT would pass the filter unmasked.
            mask < "$f" \
              | { grep -E '^(FACT|RESULT|SCRIPT|PACKET|GPGLINE|state_|restart_|external_)' || true; } \
              | cut -c1-220 | head -n 120 | sed 's/^/OUTPUT /'
            echo "----- END MASKED OUTPUT";;
    esac
  done
done
fact "stored_files_found=$found dirs=[$DIRS]"
[ "$found" -gt 0 ] || bad "no_stored_files"

echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
[ "$incomplete" -eq 0 ] && echo "SCRIPT RAN CORRECTLY - receipts and scripts audited masked, read-only" || { echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; }
