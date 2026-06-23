#!/usr/bin/env bash
# Homebrew installation and package management
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

# -----------------------------------------------------
# Homebrew bootstrap
# -----------------------------------------------------
if ! command -v brew >/dev/null 2>&1; then
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  else
    green "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
else
  yellow "Homebrew already installed"
fi

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

if ! command -v brew >/dev/null 2>&1; then
  red "Homebrew installation finished, but brew is still not available on PATH."
  red "Open a new terminal or add Homebrew shellenv to your shell, then re-run this script."
  exit 1
fi

brew update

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

# Cleanup
green "Running cleanup..."
brew cleanup || true

green "✅ Homebrew setup complete!"
