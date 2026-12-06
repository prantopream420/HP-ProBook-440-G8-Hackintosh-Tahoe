#!/bin/zsh
set -euo pipefail

echo "==> Applying Mac-style Command/Option keymapping (Alt <-> Command)..."
hidutil property --set '{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x7000000E2,"HIDKeyboardModifierMappingDst":0x7000000E3},{"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E2},{"HIDKeyboardModifierMappingSrc":0x7000000E6,"HIDKeyboardModifierMappingDst":0x7000000E7},{"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E6}]}' >/dev/null

mkdir -p "$HOME/Library/LaunchAgents"
cat <<'PLIST' > "$HOME/Library/LaunchAgents/com.local.KeyRemapping.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.local.KeyRemapping</string>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/bin/hidutil</string>
        <string>property</string>
        <string>--set</string>
        <string>{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x7000000E2,"HIDKeyboardModifierMappingDst":0x7000000E3},{"HIDKeyboardModifierMappingSrc":0x7000000E3,"HIDKeyboardModifierMappingDst":0x7000000E2},{"HIDKeyboardModifierMappingSrc":0x7000000E6,"HIDKeyboardModifierMappingDst":0x7000000E7},{"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E6}]}</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
PLIST
plutil -lint "$HOME/Library/LaunchAgents/com.local.KeyRemapping.plist"

echo "==> Tuning trackpad speed, tap-to-click, and UI animations..."
defaults write -g com.apple.trackpad.scaling -float 2.0
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults write com.apple.dock expose-animation-duration -float 0.12
defaults write -g NSWindowResizeTime -float 0.001
killall Dock 2>/dev/null || true

if [[ $EUID -eq 0 ]]; then
  echo "==> Mounting EFI (disk0s1) to switch VoodooI2C from polling to GPIO interrupt mode..."
  diskutil mount disk0s1 >/dev/null
  EFI_MOUNT=$(diskutil info -plist disk0s1 | python3 -c "import sys, plistlib; print(plistlib.loads(sys.stdin.buffer.read()).get('MountPoint', ''))")
  CONFIG="$EFI_MOUNT/EFI/OC/config.plist"
  cp "$CONFIG" "${CONFIG}.bak.ui.$(date +%Y%m%d-%H%M%S)"
  python3 - "$CONFIG" <<'PYEOF'
import plistlib, sys
cfg_path = sys.argv[1]
with open(cfg_path, "rb") as f:
    cfg = plistlib.load(f)
nvram = cfg["NVRAM"]["Add"]["7C436110-AB2A-4BBB-A880-FE41995C9F82"]
args = [a for a in nvram.get("boot-args", "").split() if a not in ("-vi2c-force-polling", "-btleadv")]
nvram["boot-args"] = " ".join(args)
with open(cfg_path, "wb") as f:
    plistlib.dump(cfg, f, sort_keys=False)
PYEOF
  plutil -lint "$CONFIG"
  diskutil unmount disk0s1 >/dev/null
  echo "==> EFI updated; reboot to activate GPIO interrupt trackpad mode."
else
  echo "==> Note: Re-run with 'sudo zsh $0' if you also want to remove '-vi2c-force-polling' from EFI config.plist."
fi
