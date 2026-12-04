#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/_lib.sh"

echo "==> Installing Claude Code settings"

check_commands jq || exit 1

SRC="$DOTFILES_DIR/claude/settings.json"
DEST="$HOME/.claude/settings.json"

mkdir -p "$HOME/.claude"

if [[ -f "$DEST" ]]; then
    # Backup existing settings
    BACKUP="${DEST}.bak.$(date +%Y%m%d%H%M%S)"
    echo "  [BACKUP] $DEST -> $BACKUP"
    cp "$DEST" "$BACKUP"

    # Deep merge: existing (base) * dotfiles (override)
    TMPFILE="$(mktemp)"
    trap 'rm -f "$TMPFILE"' EXIT
    jq -s '.[0] * .[1]' "$DEST" "$SRC" > "$TMPFILE"
    mv "$TMPFILE" "$DEST"
    trap - EXIT
    echo "  [MERGE] $SRC -> $DEST"
else
    cp "$SRC" "$DEST"
    echo "  [COPY] $SRC -> $DEST"
fi

# Add shell alias and env vars for Claude Code
case "$(basename "$SHELL")" in
    bash) RC_FILE="$HOME/.bashrc" ;;
    zsh)  RC_FILE="$HOME/.zshrc" ;;
    *)    RC_FILE=""; echo "  [WARN] Unsupported shell: $SHELL. Skipping rc setup." ;;
esac

if [[ -n "$RC_FILE" ]]; then
    for LINE in \
        "alias ccd='claude --dangerously-skip-permissions'" \
        "export CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1"; do
        # Match on the name only, so an existing line with other quoting counts.
        if [[ -f "$RC_FILE" ]] && grep -q "^${LINE%%=*}=" "$RC_FILE"; then
            echo "  [SKIP] Already in $RC_FILE: ${LINE%%=*}"
        else
            echo "$LINE" >> "$RC_FILE"
            echo "  [ADD] $LINE -> $RC_FILE"
        fi
    done
fi

echo "==> Claude Code settings installed"
