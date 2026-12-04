#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/_lib.sh"

FONT_DIR="$HOME/.local/share/fonts"
# Nerd Fonts release assets: JetBrains Mono for Latin, D2Coding for Hangul
FONTS=(JetBrainsMono D2Coding)

echo "==> Installing fonts"

check_commands curl unzip fc-cache || exit 1

mkdir -p "$FONT_DIR"

for font in "${FONTS[@]}"; do
    echo "  [DOWNLOAD] ${font} Nerd Font (latest)"
    tmp_zip="$(mktemp /tmp/font-XXXXXX.zip)"
    if curl -fsSL -o "$tmp_zip" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${font}.zip"; then
        unzip -o -q "$tmp_zip" '*.ttf' -d "$FONT_DIR"
    else
        echo "  [WARN] Failed to install ${font} Nerd Font"
    fi
    rm -f "$tmp_zip"
done

echo "  [REFRESH] Font cache"
fc-cache -f "$FONT_DIR"

echo "==> Fonts installed"
