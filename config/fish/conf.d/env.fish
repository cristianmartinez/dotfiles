# Fish Environment Configuration
# Loaded by ALL Fish shells (interactive + non-interactive)
# This ensures tools work in terminal, Claude Code, scripts, and CI/CD

# ============================================================
# PATH Configuration
# ============================================================
set -gx PATH $HOME/.local/bin $PATH
set -gx PATH $HOME/.homebrew/bin $PATH

# ============================================================
# Environment Variables
# ============================================================
# Homebrew cask options for local install:
# - Install GUI apps to ~/Applications instead of /Applications (no sudo needed)
# - Store casks in local Homebrew directory instead of system-wide
set -gx HOMEBREW_CASK_OPTS "--appdir=$HOME/Applications --caskroom=$HOME/.homebrew/Caskroom"

# ============================================================
# Tool Integrations (Required for non-interactive shells)
# ============================================================
# direnv - Load environment variables per directory
if command -v direnv >/dev/null
    direnv hook fish | source
end

# mise (runtime version manager) - MUST be in conf.d for Claude Code
if command -v mise >/dev/null
    mise activate fish | source
end
