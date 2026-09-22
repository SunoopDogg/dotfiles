#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/_lib.sh"

UNIT="app-dev.lizardbyte.app.Sunshine.service"

echo "==> Enabling sunshine autostart"

# Check if sunshine is installed
if ! command -v sunshine &>/dev/null; then
    echo "  [WARN] sunshine is not installed. Skipping."
    exit 0
fi

check_commands systemctl || exit 1

# systemctl --user acts on the real home, so a fake HOME is not a sandbox here.
if [[ "$HOME" != "$(getent passwd "$USER" | cut -d: -f6)" ]]; then
    echo "  [SKIP] HOME is not the real home of $USER; not enabling the unit."
    exit 0
fi

# The package ships a user unit that starts with the graphical session and
# restarts on failure.
systemctl --user enable "$UNIT"
echo "  [ENABLE] $UNIT"

echo "==> sunshine autostart enabled"
