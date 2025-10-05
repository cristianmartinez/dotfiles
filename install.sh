#!/usr/bin/env bash
# Dotfiles installation - Main entry point
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES_DIR

# Source utilities
source "$DOTFILES_DIR/scripts/utils.sh"

green "==> Starting dotfiles setup"

# Run installation scripts in order
"$DOTFILES_DIR/scripts/preflight.sh"
"$DOTFILES_DIR/scripts/homebrew.sh"
"$DOTFILES_DIR/scripts/shell.sh"
"$DOTFILES_DIR/scripts/git.sh"
"$DOTFILES_DIR/scripts/claude.sh"
"$DOTFILES_DIR/scripts/fish.sh"
"$DOTFILES_DIR/scripts/mise.sh"
"$DOTFILES_DIR/scripts/macos.sh"

green "✅ Dotfiles setup complete!"
yellow "Next steps:"
echo "  - Restart your terminal or run: exec fish"
echo "  - Run 'direnv allow' in project directories as needed"
