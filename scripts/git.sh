#!/usr/bin/env bash
# Git configuration setup
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Configuring Git..."

# Prompt for git user information if not already configured
GIT_USER_NAME=$(git config --global user.name 2>/dev/null || echo "")
GIT_USER_EMAIL=$(git config --global user.email 2>/dev/null || echo "")

if [ -z "$GIT_USER_NAME" ]; then
  read -p "Enter your Git name: " GIT_USER_NAME
fi

if [ -z "$GIT_USER_EMAIL" ]; then
  read -p "Enter your Git email: " GIT_USER_EMAIL
fi

# Generate gitconfig from template
if [ -f "$DOTFILES_DIR/config/git/gitconfig" ]; then
  # Backup existing .gitconfig if it exists and is not a symlink
  if [ -f "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ]; then
    yellow "Backing up existing .gitconfig to .gitconfig.backup"
    cp "$HOME/.gitconfig" "$HOME/.gitconfig.backup"
  fi

  sed -e "s/__GIT_USER_NAME__/$GIT_USER_NAME/" \
      -e "s/__GIT_USER_EMAIL__/$GIT_USER_EMAIL/" \
      "$DOTFILES_DIR/config/git/gitconfig" > "$HOME/.gitconfig"
  green "Git configuration created with user: $GIT_USER_NAME <$GIT_USER_EMAIL>"
fi

green "✅ Git configured!"
