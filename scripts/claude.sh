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

# Symlink settings.json
if [ -f "$DOTFILES_DIR/config/claude/settings.json" ]; then
  ln -sf "$DOTFILES_DIR/config/claude/settings.json" "$CLAUDE_CONFIG_DIR/settings.json"
  yellow "Symlinked settings.json"
fi

# Symlink CLAUDE.md (global instructions)
if [ -f "$DOTFILES_DIR/config/claude/CLAUDE.md" ]; then
  ln -sf "$DOTFILES_DIR/config/claude/CLAUDE.md" "$CLAUDE_CONFIG_DIR/CLAUDE.md"
  yellow "Symlinked CLAUDE.md"
fi

# Symlink skills directory (global skills)
if [ -d "$DOTFILES_DIR/config/claude/skills" ]; then
  # Backup existing skills if it's not a symlink
  if [ -e "$CLAUDE_CONFIG_DIR/skills" ] && [ ! -L "$CLAUDE_CONFIG_DIR/skills" ]; then
    SKILLS_BACKUP="$(backup_path "$CLAUDE_CONFIG_DIR/skills")"
    yellow "Backing up existing skills directory to $SKILLS_BACKUP"
    mv "$CLAUDE_CONFIG_DIR/skills" "$SKILLS_BACKUP"
  fi

  ln -sf "$DOTFILES_DIR/config/claude/skills" "$CLAUDE_CONFIG_DIR/skills"
  yellow "Symlinked skills directory"
fi

green "✅ Claude Code configured!"
