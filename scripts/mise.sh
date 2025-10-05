#!/usr/bin/env bash
# mise (runtime version manager) setup
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Installing latest Node.js via mise..."

# Ensure mise is available
if ! command -v mise >/dev/null 2>&1; then
  red "mise not found! Please run homebrew.sh first."
  exit 1
fi

mise use -g node@latest
npm config set legacy-peer-deps true || true

green "✅ Node.js installed via mise!"
