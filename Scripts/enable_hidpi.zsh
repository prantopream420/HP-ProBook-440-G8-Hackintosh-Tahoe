#!/bin/zsh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Please run with sudo: sudo zsh $0"
  exit 1
fi

SCRIPT_DIR="${0:A:h}"
SRC_PLIST="${SCRIPT_DIR}/DisplayProductID-818b"
DST_DIR="/Library/Displays/Contents/Resources/Overrides/DisplayVendorID-6af"
DST_PLIST="${DST_DIR}/DisplayProductID-818b"

if [[ ! -f "$SRC_PLIST" ]]; then
  echo "ERROR: Could not find DisplayProductID-818b next to this script ($SRC_PLIST)"
  exit 1
fi

echo "==> Enabling WindowServer HiDPI support..."
defaults write /Library/Preferences/com.apple.windowserver.plist DisplayResolutionEnabled -bool true

echo "==> Installing DisplayOverride for AUO818B (VendorID 0x6af, ProductID 0x818b)..."
mkdir -p "$DST_DIR"
cp "$SRC_PLIST" "$DST_PLIST"
chown root:wheel "$DST_DIR" "$DST_PLIST"
chmod 755 "$DST_DIR"
chmod 644 "$DST_PLIST"
plutil -lint "$DST_PLIST"

echo "==> Done! Please reboot, then open System Settings -> Displays to pick a HiDPI resolution (recommended: 1600x900 or 1536x864 or 1440x810)."
