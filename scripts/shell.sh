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
  ZSHENV_BACKUP="$(backup_path "$HOME/.zshenv")"
  yellow "Backing up existing ~/.zshenv to $ZSHENV_BACKUP"
  mv "$HOME/.zshenv" "$ZSHENV_BACKUP"
fi

if [ -f "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
  ZSHRC_BACKUP="$(backup_path "$HOME/.zshrc")"
  yellow "Backing up existing ~/.zshrc to $ZSHRC_BACKUP"
  mv "$HOME/.zshrc" "$ZSHRC_BACKUP"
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
  if grep -q "#=== Dotfiles: Homebrew ===" "$BASH_PROFILE" 2>/dev/null; then
    sed -i.bak '/#=== Dotfiles: Homebrew ===/,/#=== End Dotfiles ===/d' "$BASH_PROFILE"
  fi

  cat >> "$BASH_PROFILE" << 'EOF'

#=== Dotfiles: Homebrew ===
export PATH="$HOME/.local/bin:$PATH"

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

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
