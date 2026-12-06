#!/bin/zsh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Please run with sudo: sudo zsh $0"
  exit 1
fi

echo "==> Disabling display power-off (FB0) and broken S0ix/Clamshell sleep..."
pmset -a displaysleep 0
pmset -a sleep 0
pmset -a disablesleep 1
pmset -a hibernatemode 0
pmset -a standby 0
pmset -a autopoweroff 0 2>/dev/null || true
pmset -a powernap 0
pmset -a proximitywake 0
pmset -a tcpkeepalive 0
pmset -a womp 0

# Keep Low Power Mode on battery for efficiency while display stays awake
pmset -b lowpowermode 1
pmset -c lowpowermode 0

echo "==> Updated power settings:"
pmset -g custom
