#!/usr/bin/env bash
# Claude Code configuration
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Setting up Claude Code..."

# Symlink Claude Code settings
CLAUDE_CONFIG_DIR="$HOME/.claude"
mkdir -p "$CLAUDE_CONFIG_DIR"

if [ -f "$DOTFILES_DIR/config/claude/settings.json" ]; then
  ln -sf "$DOTFILES_DIR/config/claude/settings.json" "$CLAUDE_CONFIG_DIR/settings.json"
fi

if [ -f "$DOTFILES_DIR/config/claude/CLAUDE.md" ]; then
  ln -sf "$DOTFILES_DIR/config/claude/CLAUDE.md" "$CLAUDE_CONFIG_DIR/CLAUDE.md"
fi

green "✅ Claude Code configured!"
