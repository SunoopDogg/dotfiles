#!/usr/bin/env bash
# Headless Sunshine host setup for airo-workstation: fake-EDID Xorg snippet
# (keeps DP-0/DP-2 alive with the monitors powered off) and GDM autologin.
# Machine-specific and needs root, so it is NOT an install.sh module.
# The edid-*.bin serials are zeroed (public repo); scrub fresh dumps too.
#
#   sudo ./sunshine/install.sh && sudo systemctl restart gdm
#   ROOT=$(mktemp -d) ./sunshine/install.sh   # dry run, no sudo
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${ROOT:-}"

# Guard against the black-screen case; see the conf header.
if ! lspci -s e1:00.0 2>/dev/null | grep -q NVIDIA; then
    echo "[ERROR] No NVIDIA GPU at e1:00.0 -- this config is for airo-workstation only."
    exit 1
fi

install -Dvm 644 -t "$ROOT/etc/X11" "$src"/edid-DP-*.bin
install -Dvm 644 -t "$ROOT/etc/X11/xorg.conf.d" "$src/10-nvidia-fake-edid.conf"

# GDM has no drop-in dir, so edit [daemon] in place (idempotent).
gdm="$ROOT/etc/gdm3/custom.conf"
mkdir -p "$(dirname "$gdm")"
[[ -f "$gdm" ]] || printf '[daemon]\n' > "$gdm"
sed -i -e '/^AutomaticLogin\(Enable\)\?=/d' \
       -e "/^\[daemon\]/a AutomaticLoginEnable=true\nAutomaticLogin=${SUDO_USER:-$USER}" "$gdm"
grep -n '^AutomaticLogin' "$gdm"

echo
echo "Now restart the display manager: sudo systemctl restart gdm"
echo "Rollback: sudo $src/rollback.sh"
