#!/usr/bin/env bash
# Shell profile configuration (bash/zsh)
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Configuring shell profiles..."

# ============================================================
# Zsh Configuration (symlink approach)
# ============================================================
green "Setting up Zsh configuration..."

# Backup existing configs if they exist and aren't symlinks
if [ -f "$HOME/.zshenv" ] && [ ! -L "$HOME/.zshenv" ]; then
  yellow "Backing up existing ~/.zshenv to ~/.zshenv.backup"
  mv "$HOME/.zshenv" "$HOME/.zshenv.backup"
fi

if [ -f "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
  yellow "Backing up existing ~/.zshrc to ~/.zshrc.backup"
  mv "$HOME/.zshrc" "$HOME/.zshrc.backup"
fi

# Symlink zsh configs
ln -sf "$DOTFILES_DIR/config/zsh/zshenv" "$HOME/.zshenv"
ln -sf "$DOTFILES_DIR/config/zsh/zshrc" "$HOME/.zshrc"

yellow "Symlinked ~/.zshenv and ~/.zshrc"

# ============================================================
# Bash Configuration (annotated block approach)
# ============================================================
green "Setting up Bash configuration..."

for BASH_PROFILE in "$HOME/.bashrc" "$HOME/.bash_profile"; do
  touch "$BASH_PROFILE"

  if grep -q "#=== Dotfiles: Local Homebrew ===" "$BASH_PROFILE" 2>/dev/null; then
    sed -i.bak '/#=== Dotfiles: Local Homebrew ===/,/#=== End Dotfiles ===/d' "$BASH_PROFILE"
  fi

  cat >> "$BASH_PROFILE" << 'EOF'

#=== Dotfiles: Local Homebrew ===
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.homebrew/bin:$PATH"
export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications --caskroom=$HOME/.homebrew/Caskroom"

# mise activation
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

# direnv
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook bash)"
fi
#=== End Dotfiles ===
EOF
done

yellow "Added configuration blocks to Bash profiles"

# ============================================================
# Apply Changes to Current Shell
# ============================================================
CURRENT_SHELL="$(basename "$SHELL")"
if [ "$CURRENT_SHELL" = "zsh" ]; then
  set +u
  source "$HOME/.zshenv" 2>/dev/null || true
  source "$HOME/.zshrc" 2>/dev/null || true
  set -u
elif [ "$CURRENT_SHELL" = "bash" ]; then
  set +u
  source "$HOME/.bashrc" 2>/dev/null || source "$HOME/.bash_profile" 2>/dev/null || true
  set -u
fi

green "✅ Shell profiles configured!"
yellow "Note: Changes to zsh configs in dotfiles repo will reflect immediately (symlinked)"
