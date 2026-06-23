#!/usr/bin/env bash
# Shared utility functions for dotfiles installation

# Colors for output
green() { printf "\033[0;32m%s\033[0m\n" "$*"; }
yellow() { printf "\033[1;33m%s\033[0m\n" "$*"; }
red() { printf "\033[0;31m%s\033[0m\n" "$*"; }

timestamp() {
  date +%Y%m%d_%H%M%S
}

backup_path() {
  local path="$1"
  echo "$path.backup.$(timestamp)"
}

# Get dotfiles directory (parent of scripts directory)
get_dotfiles_dir() {
  local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  echo "$(dirname "$script_dir")"
}

# Export common variables
export DOTFILES_DIR="${DOTFILES_DIR:-$(get_dotfiles_dir)}"
