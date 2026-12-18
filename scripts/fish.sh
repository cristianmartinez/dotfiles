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
  FISH_CONFIG_BACKUP="$(backup_path "$FISH_CONFIG_DIR/config.fish")"
  yellow "Backing up existing config.fish to $FISH_CONFIG_BACKUP"
  mv "$FISH_CONFIG_DIR/config.fish" "$FISH_CONFIG_BACKUP"
fi

ln -sf "$DOTFILES_DIR/config/fish/config.fish" "$FISH_CONFIG_DIR/config.fish"

# Keep the Rex prompt separate from any global Starship configuration.
mkdir -p "$HOME/.config/rex"
REX_PROMPT="$HOME/.config/rex/starship.toml"
if [ -f "$REX_PROMPT" ] && [ ! -L "$REX_PROMPT" ]; then
  REX_BACKUP="$(backup_path "$REX_PROMPT")"
  yellow "Backing up the existing Rex prompt to $REX_BACKUP"
  mv "$REX_PROMPT" "$REX_BACKUP"
fi
ln -sf "$DOTFILES_DIR/config/rex/starship.toml" "$REX_PROMPT"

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

fish -c "fisher install IlanCosman/tide@v6 jethrokuan/z"
if [ ! -f "$FISH_CONFIG_DIR/functions/_tide_2_line_prompt.fish" ]; then
  red "Tide did not install. Check your connection and re-run scripts/fish.sh."
  exit 1
fi

# Set Fish as default shell
FISH_PATH="$(command -v fish)"
if ! grep -q "$FISH_PATH" /etc/shells; then
  green "Adding Fish to /etc/shells..."
  echo "$FISH_PATH" | sudo tee -a /etc/shells
fi

if [ "$SHELL" != "$FISH_PATH" ]; then
  green "Setting Fish as default shell..."
  chsh -s "$FISH_PATH"
fi

green "✅ Fish shell configured!"
