#!/usr/bin/env sh
# Skavur installer for Linux/macOS - transactional: verify before replace
set -eu
REPO=jeulate90/skavur-releases
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)
case "$ARCH" in x86_64) ARCH=amd64;; aarch64|arm64) ARCH=arm64;; *) echo "unsupported arch $ARCH"; exit 1;; esac
BIN="skavur-${OS}-${ARCH}"
# Private distribution: set SKAVUR_BASE_URL to an invite-bundle or
# Nordvaekst-hosted directory containing the binaries + SHA256SUMS.
# Checksum verification below is never skipped, whatever the source.
BASE="${SKAVUR_BASE_URL:-https://github.com/${REPO}/releases/download/v1.7.2}"
DEST="${HOME}/.local/bin"
mkdir -p "$DEST"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
echo "Downloading $BIN"
curl -fsSL "$BASE/$BIN" -o "$TMP/$BIN"
curl -fsSL "$BASE/SHA256SUMS" -o "$TMP/SHA256SUMS"
cd "$TMP"
if command -v sha256sum >/dev/null 2>&1; then
  grep " $BIN\$" SHA256SUMS | sha256sum -c -
elif command -v shasum >/dev/null 2>&1; then
  grep " $BIN\$" SHA256SUMS | shasum -a 256 -c -
else
  echo "no sha256 utility found - refusing unverified install"; exit 1
fi
chmod +x "$TMP/$BIN"
"$TMP/$BIN" version
# Verified. Atomic replace with rollback copy.
if [ -f "$DEST/skavur" ]; then cp -a "$DEST/skavur" "$DEST/skavur.bak"; fi
mv "$TMP/$BIN" "$DEST/skavur.new"
mv "$DEST/skavur.new" "$DEST/skavur"
"$DEST/skavur" version
echo "Installed to $DEST/skavur - ensure $DEST is on your PATH"
