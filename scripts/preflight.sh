#!/usr/bin/env bash
# Pre-flight checks for dotfiles installation
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Running pre-flight checks..."

# Check for Command Line Tools (needed for git)
if ! xcode-select -p &>/dev/null; then
  yellow "Command Line Tools not found. Installing..."
  xcode-select --install
  echo "Please wait for Command Line Tools installation to complete, then run this script again."
  exit 0
fi

# Create ~/Applications directory for cask installations
mkdir -p "$HOME/Applications"

# Check internet connectivity
if ! curl -s --connect-timeout 5 https://github.com >/dev/null; then
  red "Cannot reach GitHub. Please check your internet connection."
  exit 1
fi

green "Pre-flight checks passed!"
