#!/bin/zsh
set -euo pipefail

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

DMG="$TMP_DIR/eqMac.dmg"
MNT="$TMP_DIR/mnt"
EXPECTED_SHA="b70af007a66efb5e25d368ae51f8510a23e1fc0e016a0891f3d1692caed226c2"

echo "==> Downloading eqMac v1.9.2..."
curl -sL "https://github.com/bitgapp/eqMac/releases/download/v1.9.2/eqMac.dmg" -o "$DMG"

ACTUAL_SHA=$(shasum -a 256 "$DMG" | awk '{print $1}')
if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
  echo "ERROR: SHA-256 mismatch ($ACTUAL_SHA != $EXPECTED_SHA)"
  exit 1
fi

echo "==> Installing /Applications/eqMac.app..."
hdiutil attach "$DMG" -nobrowse -quiet -mountpoint "$MNT"
rm -rf /Applications/eqMac.app
cp -R "$MNT/eqMac.app" /Applications/eqMac.app
hdiutil detach "$MNT" -quiet
xattr -cr /Applications/eqMac.app
open -a /Applications/eqMac.app

echo "==> Done! Open eqMac from the menu bar to approve its audio driver, boost Volume, and tune Bass/EQ."
