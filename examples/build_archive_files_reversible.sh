#!/usr/bin/env bash
# lane: build
# EXAMPLE: move a list of files into a root-only archive, prove it, auto-rollback on any failure
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
FILES="CHANGE_ME"     # one path per line, from a recon that showed nothing uses them
SERVICES="CHANGE_ME"  # services that must stay in the same state, space separated
# ---- refuse to run until configured ----
for v in FILES SERVICES; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# Move a list of files (proven unused by a recon first) into a root-only archive folder. Reversible: rollback moves every file back unchanged.
# Prints counts and paths only, never contents or hashes. Delete the archive after ~14 days.
set -Eeuo pipefail
TS=$(date -u +%Y%m%dT%H%M%SZ)
ARCH=${ARCH_BASE:-/var/lib/skavur-runs}/env-archive-$TS-$$
FILES=${FILES:-}
SERVICES=${SERVICES:-}
fact(){ echo "FACT $*"; }
done_ok(){ echo "state_mutation_performed=$1"; echo restart_performed=false; echo external_send=false; }

# Preflight: every file present, regular, not a symlink. Nothing changes if this fails.
n=0; for f in $FILES; do
  [ -f "$f" ] && [ ! -L "$f" ] || { fact "preflight file=$f missing_or_not_regular"; done_ok false; echo "SCRIPT FAILED - preflight, nothing changed"; exit 1; }
  n=$((n+1)); done
fact "before files_in_place=$n"
declare -A BEFORE; for s in $SERVICES; do BEFORE[$s]=$(systemctl is-active "$s" 2>&1 || true); fact "before service=$s active=${BEFORE[$s]}"; done

install -d -m 0700 -o root -g root "$ARCH" "$ARCH/files"
: > "$ARCH/moved.list"; chmod 600 "$ARCH/moved.list"
cat > "$ARCH/rollback.sh" <<EOS
#!/usr/bin/env bash
# Moves every archived file back to its original path (owner, mode, times kept by mv).
set -eu
while IFS= read -r p; do [ -n "\$p" ] || continue; mv -n -- "$ARCH/files\$p" "\$p"; echo "restored \$p"; done < "$ARCH/moved.list"
EOS
chmod 700 "$ARCH/rollback.sh"
trap 'bash "$ARCH/rollback.sh" >/dev/null 2>&1; done_ok true; echo "SCRIPT FAILED - rolled back (files moved back)"; exit 1' ERR TERM

# The change: one file at a time, logged before the next
for f in $FILES; do
  dest="$ARCH/files$f"; install -d -m 0700 "$(dirname "$dest")"
  mv -n -- "$f" "$dest"; [ -f "$dest" ] && [ ! -e "$f" ]
  printf '%s\n' "$f" >> "$ARCH/moved.list"
done

# Prove: originals gone, archive complete, archive root-only, services unchanged
gone=0; kept=0; for f in $FILES; do [ ! -e "$f" ] && gone=$((gone+1)); [ -f "$ARCH/files$f" ] && kept=$((kept+1)); done
[ "$gone" -eq "$n" ] && [ "$kept" -eq "$n" ]
[ "$(stat -c '%U:%G %a' "$ARCH")" = "root:root 700" ]
fact "after originals_removed=$gone archived=$kept archive=$ARCH perms=$(stat -c '%U:%G %a' "$ARCH")"
for s in $SERVICES; do a=$(systemctl is-active "$s" 2>&1 || true); fact "after service=$s active=$a"; [ "$a" = "${BEFORE[$s]}" ]; done
trap - ERR TERM
echo "CARD: $n files moved to root-only archive $ARCH (delete after ~14 days) | rollback: bash $ARCH/rollback.sh"
done_ok true
echo "SCRIPT RAN CORRECTLY - $n files archived root-only, nothing printed from contents"
