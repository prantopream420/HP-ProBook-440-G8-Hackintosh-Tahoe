#!/bin/zsh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Please run with sudo: sudo zsh $0"
  exit 1
fi

echo "==> Applying Hackintosh-safe power, sleep, and battery settings..."

# Disable hibernation & DarkWake features that drain battery or cause wake panics on Tiger Lake Hackintosh
pmset -a hibernatemode 0
pmset -a standby 0
pmset -a autopoweroff 0 2>/dev/null || true
pmset -a powernap 0
pmset -a proximitywake 0
pmset -a tcpkeepalive 0
pmset -a womp 0
pmset -a ttyskeepawake 1

# Battery profile: enable Low Power Mode, dim display before sleep, sensible sleep timers
pmset -b lowpowermode 1
pmset -b halfdim 1
pmset -b lessbright 1
pmset -b displaysleep 5
pmset -b sleep 15
pmset -b disksleep 10

# AC profile: full performance, display sleep at 10m, never auto-sleep on AC
pmset -c lowpowermode 0
pmset -c displaysleep 10
pmset -c sleep 0
pmset -c disksleep 0

# Remove unused sleepimage if present to reclaim disk space (safe with hibernatemode 0)
if [[ -f /var/vm/sleepimage ]]; then
  rm -f /var/vm/sleepimage
  echo "==> Removed /var/vm/sleepimage"
fi

echo "==> Updated power settings:"
pmset -g custom
