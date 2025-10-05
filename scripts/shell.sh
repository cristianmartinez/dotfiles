#!/usr/bin/env bash
# Shell profile configuration (bash/zsh)
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Adding Homebrew to shell profiles..."

for SHELL_PROFILE in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile"; do
  touch "$SHELL_PROFILE"

  # Remove existing block if present, then add fresh one
  if grep -q "#=== Dotfiles: Local Homebrew ===" "$SHELL_PROFILE" 2>/dev/null; then
    sed -i.bak '/#=== Dotfiles: Local Homebrew ===/,/#=== End Dotfiles ===/d' "$SHELL_PROFILE"
  fi

  # Add our marked block
  cat >> "$SHELL_PROFILE" << 'EOF'

#=== Dotfiles: Local Homebrew ===
export PATH="$HOME/.homebrew/bin:$PATH"
export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications --caskroom=$HOME/.homebrew/Caskroom"
#=== End Dotfiles ===
EOF
done

yellow "Added Homebrew to shell profiles"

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
