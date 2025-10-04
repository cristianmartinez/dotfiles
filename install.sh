#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

green() { printf "\033[0;32m%s\033[0m\n" "$*"; }
yellow() { printf "\033[1;33m%s\033[0m\n" "$*"; }
red() { printf "\033[0;31m%s\033[0m\n" "$*"; }

green "==> Starting dotfiles setup"

# -----------------------------------------------------
# 1. Local Homebrew bootstrap
# -----------------------------------------------------
LOCAL_BREW="$HOME/.homebrew"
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
# 2. Install packages from Brewfile
# -----------------------------------------------------
green "Installing packages from Brewfile..."
if [ -f "$DOTFILES_DIR/Brewfile" ]; then
  brew bundle --file="$DOTFILES_DIR/Brewfile"
else
  red "Brewfile not found!"
  exit 1
fi

# -----------------------------------------------------
# 3. Symlink configurations
# -----------------------------------------------------
green "Symlinking configurations..."

# Git configuration
if [ -f "$DOTFILES_DIR/config/git/gitconfig" ]; then
  ln -sf "$DOTFILES_DIR/config/git/gitconfig" "$HOME/.gitconfig"
fi

# Claude Code settings
CLAUDE_CONFIG_DIR="$HOME/.claude"
mkdir -p "$CLAUDE_CONFIG_DIR"
if [ -f "$DOTFILES_DIR/config/claude/settings.json" ]; then
  ln -sf "$DOTFILES_DIR/config/claude/settings.json" "$CLAUDE_CONFIG_DIR/settings.json"
fi
if [ -f "$DOTFILES_DIR/config/claude/CLAUDE.md" ]; then
  ln -sf "$DOTFILES_DIR/config/claude/CLAUDE.md" "$CLAUDE_CONFIG_DIR/CLAUDE.md"
fi

# Fish shell
FISH_CONFIG_DIR="$HOME/.config/fish"
mkdir -p "$FISH_CONFIG_DIR"

if [ -f "$FISH_CONFIG_DIR/config.fish" ] && [ ! -L "$FISH_CONFIG_DIR/config.fish" ]; then
  yellow "Backing up existing config.fish to config.fish.backup"
  mv "$FISH_CONFIG_DIR/config.fish" "$FISH_CONFIG_DIR/config.fish.backup"
fi

ln -sf "$DOTFILES_DIR/config/fish/config.fish" "$FISH_CONFIG_DIR/config.fish"

if [ -d "$DOTFILES_DIR/config/fish/functions" ]; then
  for func in "$DOTFILES_DIR/config/fish/functions"/*.fish; do
    [ -f "$func" ] && ln -sf "$func" "$FISH_CONFIG_DIR/functions/$(basename "$func")"
  done
fi

if [ -d "$DOTFILES_DIR/config/fish/conf.d" ]; then
  mkdir -p "$FISH_CONFIG_DIR/conf.d"
  for conf in "$DOTFILES_DIR/config/fish/conf.d"/*.fish; do
    [ -f "$conf" ] && ln -sf "$conf" "$FISH_CONFIG_DIR/conf.d/$(basename "$conf")"
  done
fi

# -----------------------------------------------------
# 4. Install Fisher and plugins
# -----------------------------------------------------
green "Installing Fisher and plugins..."
if ! command -v fisher >/dev/null 2>&1; then
  fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"
fi

fish -c "fisher install IlanCosman/tide@v6 jethrokuan/z" || true

# -----------------------------------------------------
# 5. Set Fish as default shell
# -----------------------------------------------------
FISH_PATH="$LOCAL_BREW/bin/fish"
if ! grep -q "$FISH_PATH" /etc/shells; then
  green "Adding Fish to /etc/shells..."
  echo "$FISH_PATH" | sudo tee -a /etc/shells
fi

if [ "$SHELL" != "$FISH_PATH" ]; then
  green "Setting Fish as default shell..."
  chsh -s "$FISH_PATH"
fi

# -----------------------------------------------------
# 6. Install Node.js via mise
# -----------------------------------------------------
green "Installing latest Node.js via mise..."
mise use -g node@latest
npm config set legacy-peer-deps true || true

# -----------------------------------------------------
# 7. Additional Git configuration
# -----------------------------------------------------
green "Adding safe directories..."
git config --global --add safe.directory /opt/homebrew || true

# -----------------------------------------------------
# 8. Brew group permissions
# -----------------------------------------------------
green "Setting up brew group permissions (requires admin password)"
sudo dseditgroup -o create brew 2>/dev/null || true
sudo dseditgroup -o edit -a "$(whoami)" -t user brew || true

# -----------------------------------------------------
# 9. Cleanup
# -----------------------------------------------------
green "Running cleanup..."
brew cleanup || true

green "✅ Dotfiles setup complete!"
yellow "Next steps:"
echo "  - Restart your terminal or run: exec fish"
echo "  - Configure saml2aws with your credentials"
echo "  - Review Git configuration if needed"
echo "  - Run 'direnv allow' in project directories"
