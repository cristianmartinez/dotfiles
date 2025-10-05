#!/usr/bin/env bash
# Fish shell configuration and plugin setup
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Setting up Fish shell..."

# Fish shell configuration
FISH_CONFIG_DIR="$HOME/.config/fish"
mkdir -p "$FISH_CONFIG_DIR"

# Backup existing config.fish if it's not a symlink
if [ -f "$FISH_CONFIG_DIR/config.fish" ] && [ ! -L "$FISH_CONFIG_DIR/config.fish" ]; then
  yellow "Backing up existing config.fish to config.fish.backup"
  mv "$FISH_CONFIG_DIR/config.fish" "$FISH_CONFIG_DIR/config.fish.backup"
fi

ln -sf "$DOTFILES_DIR/config/fish/config.fish" "$FISH_CONFIG_DIR/config.fish"

# Symlink custom functions (won't conflict with Fisher-managed plugins)
if [ -d "$DOTFILES_DIR/config/fish/functions" ]; then
  mkdir -p "$FISH_CONFIG_DIR/functions"
  for func in "$DOTFILES_DIR/config/fish/functions"/*.fish; do
    if [ -f "$func" ]; then
      target="$FISH_CONFIG_DIR/functions/$(basename "$func")"
      # Only symlink if target doesn't exist or is already a symlink
      if [ ! -e "$target" ] || [ -L "$target" ]; then
        ln -sf "$func" "$target"
      else
        yellow "Skipping $(basename "$func") - file exists and is not a symlink"
      fi
    fi
  done
fi

# Symlink conf.d configuration files
if [ -d "$DOTFILES_DIR/config/fish/conf.d" ]; then
  mkdir -p "$FISH_CONFIG_DIR/conf.d"
  for conf in "$DOTFILES_DIR/config/fish/conf.d"/*.fish; do
    if [ -f "$conf" ]; then
      target="$FISH_CONFIG_DIR/conf.d/$(basename "$conf")"
      # Only symlink if target doesn't exist or is already a symlink
      if [ ! -e "$target" ] || [ -L "$target" ]; then
        ln -sf "$conf" "$target"
      else
        yellow "Skipping $(basename "$conf") - file exists and is not a symlink"
      fi
    fi
  done
fi

# Install Fisher and plugins
green "Installing Fisher and plugins..."

# Validate Fish is installed before running fish commands
if ! command -v fish >/dev/null 2>&1; then
  red "Fish shell not found! Please ensure Homebrew installation succeeded."
  exit 1
fi

# Check if Fisher is installed (it's a Fish function, not a binary)
if [ ! -f "$HOME/.config/fish/functions/fisher.fish" ]; then
  fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"
fi

fish -c "fisher install IlanCosman/tide@v6 jethrokuan/z" || true

# Set Fish as default shell
FISH_PATH="$LOCAL_BREW/bin/fish"
if ! grep -q "$FISH_PATH" /etc/shells; then
  green "Adding Fish to /etc/shells..."
  echo "$FISH_PATH" | sudo tee -a /etc/shells
fi

if [ "$SHELL" != "$FISH_PATH" ]; then
  green "Setting Fish as default shell..."
  chsh -s "$FISH_PATH"
fi

green "✅ Fish shell configured!"
