#!/usr/bin/env bash
# Dotfiles installation - Main entry point
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES_DIR

# Source utilities
source "$DOTFILES_DIR/scripts/utils.sh"

RUN_PREFLIGHT=true
RUN_HOMEBREW=true
RUN_SHELL=true
RUN_GIT=true
RUN_CLAUDE=true
RUN_FISH=true
RUN_REX=true
RUN_MISE=true
RUN_MACOS=false

usage() {
  cat <<EOF
Usage: ./install.sh [options]

Options:
  --core          Run preflight, Homebrew, shell, Claude, Fish, Rex, and mise setup.
                  Skips Git profile prompts and macOS preferences.
  --with-macos    Apply macOS system preferences. Skipped by default.
  --no-homebrew   Skip Homebrew install and Brewfile packages.
  --no-shell      Skip zsh/bash profile setup.
  --no-git        Skip Git profile setup.
  --no-claude     Skip Claude Code config symlinks.
  --no-fish       Skip Fish setup and default shell change.
  --no-rex        Skip Rex appearance and font configuration.
  --no-mise       Skip Node.js setup via mise.
  -h, --help      Show this help.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --core)
      RUN_GIT=false
      RUN_MACOS=false
      ;;
    --with-macos)
      RUN_MACOS=true
      ;;
    --no-homebrew)
      RUN_HOMEBREW=false
      ;;
    --no-shell)
      RUN_SHELL=false
      ;;
    --no-git)
      RUN_GIT=false
      ;;
    --no-claude)
      RUN_CLAUDE=false
      ;;
    --no-fish)
      RUN_FISH=false
      ;;
    --no-rex)
      RUN_REX=false
      ;;
    --no-mise)
      RUN_MISE=false
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      red "Unknown option: $arg"
      usage
      exit 1
      ;;
  esac
done

run_step() {
  local enabled="$1"
  local label="$2"
  local script="$3"

  if [ "$enabled" = true ]; then
    "$DOTFILES_DIR/scripts/$script"
  else
    yellow "Skipping $label"
  fi
}

green "==> Starting dotfiles setup"

# Run installation scripts in order
run_step "$RUN_PREFLIGHT" "preflight checks" "preflight.sh"
run_step "$RUN_HOMEBREW" "Homebrew setup" "homebrew.sh"
# The Homebrew step runs in a child shell. Make its tools visible on a new Mac.
if ! command -v brew >/dev/null 2>&1; then
  for brew_path in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$brew_path" ]; then
      eval "$("$brew_path" shellenv bash)"
      break
    fi
  done
fi
run_step "$RUN_SHELL" "shell profile setup" "shell.sh"
run_step "$RUN_GIT" "Git profile setup" "git.sh"
run_step "$RUN_CLAUDE" "Claude Code setup" "claude.sh"
run_step "$RUN_FISH" "Fish setup" "fish.sh"
run_step "$RUN_REX" "Rex appearance" "rex.swift"
run_step "$RUN_MISE" "mise setup" "mise.sh"
run_step "$RUN_MACOS" "macOS preferences (use --with-macos to apply)" "macos.sh"

green "✅ Dotfiles setup complete!"
yellow "Next steps:"
echo "  - Restart your terminal or run: exec fish"
echo "  - Run 'direnv allow' in project directories as needed"
