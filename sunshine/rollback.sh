#!/usr/bin/env bash
# Undo install.sh: restore stock monitor autodetection and disable autologin.
set -euo pipefail
ROOT="${ROOT:-}"
gdm="$ROOT/etc/gdm3/custom.conf"
rm -fv "$ROOT/etc/X11/xorg.conf.d/10-nvidia-fake-edid.conf" "$ROOT"/etc/X11/edid-DP-*.bin
[[ -f "$gdm" ]] && sed -i '/^AutomaticLogin\(Enable\)\?=/d' "$gdm"
echo "removed. restart the display manager: sudo systemctl restart gdm"
