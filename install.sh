#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

green() { printf "\033[0;32m%s\033[0m\n" "$*"; }
yellow() { printf "\033[1;33m%s\033[0m\n" "$*"; }
red() { printf "\033[0;31m%s\033[0m\n" "$*"; }

green "==> Starting dotfiles setup"

# -----------------------------------------------------
# 0. Pre-flight checks
# -----------------------------------------------------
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
# 2. Ensure Homebrew is in PATH for bash/zsh shells
# -----------------------------------------------------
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

# -----------------------------------------------------
# 3. Install packages from Brewfile
# -----------------------------------------------------
green "Installing packages from Brewfile..."
if [ -f "$DOTFILES_DIR/Brewfile" ]; then
  brew bundle --file="$DOTFILES_DIR/Brewfile"
else
  red "Brewfile not found!"
  exit 1
fi

# -----------------------------------------------------
# 4. Configure Git user settings
# -----------------------------------------------------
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

# Symlink custom functions (won't conflict with Fisher-managed plugins)
if [ -d "$DOTFILES_DIR/config/fish/functions" ]; then
  mkdir -p "$FISH_CONFIG_DIR/functions"
  for func in "$DOTFILES_DIR/config/fish/functions"/*.fish; do
    if [ -f "$func" ]; then
      target="$FISH_CONFIG_DIR/functions/$(basename "$func")"
      # Only symlink if target doesn't exist or is already a symlink
      if [ ! -e "$target" ] || [ -L "$target" ]; then
        ln -sf "$func" "$target"
      else
        yellow "Skipping $(basename "$func") - file exists and is not a symlink"
      fi
    fi
  done
fi

# Symlink conf.d configuration files
if [ -d "$DOTFILES_DIR/config/fish/conf.d" ]; then
  mkdir -p "$FISH_CONFIG_DIR/conf.d"
  for conf in "$DOTFILES_DIR/config/fish/conf.d"/*.fish; do
    if [ -f "$conf" ]; then
      target="$FISH_CONFIG_DIR/conf.d/$(basename "$conf")"
      # Only symlink if target doesn't exist or is already a symlink
      if [ ! -e "$target" ] || [ -L "$target" ]; then
        ln -sf "$conf" "$target"
      else
        yellow "Skipping $(basename "$conf") - file exists and is not a symlink"
      fi
    fi
  done
fi

# -----------------------------------------------------
# 5. Install Fisher and plugins
# -----------------------------------------------------
green "Installing Fisher and plugins..."

# Validate Fish is installed before running fish commands
if ! command -v fish >/dev/null 2>&1; then
  red "Fish shell not found! Please ensure Homebrew installation succeeded."
  exit 1
fi

# Check if Fisher is installed (it's a Fish function, not a binary)
if [ ! -f "$HOME/.config/fish/functions/fisher.fish" ]; then
  fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher"
fi

fish -c "fisher install IlanCosman/tide@v6 jethrokuan/z" || true

# -----------------------------------------------------
# 6. Set Fish as default shell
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
# 7. Install Node.js via mise
# -----------------------------------------------------
green "Installing latest Node.js via mise..."
mise use -g node@latest
npm config set legacy-peer-deps true || true

# -----------------------------------------------------
# 8. Git configuration complete
# -----------------------------------------------------
# All git config is handled via symlinked gitconfig

# -----------------------------------------------------
# 9. Brew group permissions
# -----------------------------------------------------
green "Setting up brew group permissions (requires admin password)"
sudo dseditgroup -o create brew 2>/dev/null || true
sudo dseditgroup -o edit -a "$(whoami)" -t user brew || true

# -----------------------------------------------------
# 10. Cleanup
# -----------------------------------------------------
green "Running cleanup..."
brew cleanup || true

green "✅ Dotfiles setup complete!"
yellow "Next steps:"
echo "  - Restart your terminal or run: exec fish"
echo "  - Run 'direnv allow' in project directories as needed"
