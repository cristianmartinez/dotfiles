#!/usr/bin/env bash
# Homebrew installation and package management
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

# -----------------------------------------------------
# Local Homebrew bootstrap
# -----------------------------------------------------
if [ ! -d "$LOCAL_BREW" ]; then
  green "Installing local Homebrew..."
  git clone https://github.com/Homebrew/brew "$LOCAL_BREW"
else
  yellow "Homebrew already installed in $LOCAL_BREW"
fi

export PATH="$LOCAL_BREW/bin:$PATH"
export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications --caskroom=$LOCAL_BREW/Caskroom"
brew update --force --quiet

# -----------------------------------------------------
# Install packages from Brewfile
# -----------------------------------------------------
green "Installing packages from Brewfile..."
if [ -f "$DOTFILES_DIR/Brewfile" ]; then
  brew bundle --file="$DOTFILES_DIR/Brewfile"
else
  red "Brewfile not found!"
  exit 1
fi

# -----------------------------------------------------
# Brew group permissions
# -----------------------------------------------------
green "Setting up brew group permissions (requires admin password)"
sudo dseditgroup -o create brew 2>/dev/null || true
sudo dseditgroup -o edit -a "$(whoami)" -t user brew || true

# Cleanup
green "Running cleanup..."
brew cleanup || true

green "✅ Homebrew setup complete!"
