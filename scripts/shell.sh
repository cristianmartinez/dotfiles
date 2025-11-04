#!/usr/bin/env bash
# Shell profile configuration (bash/zsh)
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Adding Homebrew to shell profiles..."

# Configure zsh
if [ -f "$HOME/.zshrc" ] || touch "$HOME/.zshrc"; then
  if grep -q "#=== Dotfiles: Local Homebrew ===" "$HOME/.zshrc" 2>/dev/null; then
    sed -i.bak '/#=== Dotfiles: Local Homebrew ===/,/#=== End Dotfiles ===/d' "$HOME/.zshrc"
  fi

  cat >> "$HOME/.zshrc" << 'EOF'

#=== Dotfiles: Local Homebrew ===
export PATH="$HOME/.homebrew/bin:$PATH"
export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications --caskroom=$HOME/.homebrew/Caskroom"

# mise activation
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi
#=== End Dotfiles ===
EOF
fi

# Configure bash profiles
for BASH_PROFILE in "$HOME/.bashrc" "$HOME/.bash_profile"; do
  touch "$BASH_PROFILE"

  if grep -q "#=== Dotfiles: Local Homebrew ===" "$BASH_PROFILE" 2>/dev/null; then
    sed -i.bak '/#=== Dotfiles: Local Homebrew ===/,/#=== End Dotfiles ===/d' "$BASH_PROFILE"
  fi

  cat >> "$BASH_PROFILE" << 'EOF'

#=== Dotfiles: Local Homebrew ===
export PATH="$HOME/.homebrew/bin:$PATH"
export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications --caskroom=$HOME/.homebrew/Caskroom"

# mise activation
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi
#=== End Dotfiles ===
EOF
done

yellow "Added Homebrew and mise to shell profiles"

# Source the active shell profile to apply immediately
CURRENT_SHELL="$(basename "$SHELL")"
if [ "$CURRENT_SHELL" = "zsh" ]; then
  set +u
  source "$HOME/.zshrc" 2>/dev/null || true
  set -u
elif [ "$CURRENT_SHELL" = "bash" ]; then
  set +u
  source "$HOME/.bashrc" 2>/dev/null || source "$HOME/.bash_profile" 2>/dev/null || true
  set -u
fi

green "✅ Shell profiles configured!"
