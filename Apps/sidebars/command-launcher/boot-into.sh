#!/usr/bin/env bash
set -euo pipefail

mode="${1:?usage: boot-into.sh default|nvidia|vfio}"

case "$mode" in
  default|nvidia) sudo rm -f /var/lib/gpu-mode ;;
  vfio)           echo vfio | sudo tee /var/lib/gpu-mode >/dev/null ;;
  *) echo "unknown mode: $mode"; exit 1 ;;
esac

systemctl reboot