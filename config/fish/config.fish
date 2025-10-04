# Fish Shell Configuration

# ============================================================
# PATH Configuration
# ============================================================
set -gx PATH $HOME/.local/bin $PATH
set -gx PATH $HOME/.homebrew/bin $PATH

# ============================================================
# Environment Variables
# ============================================================
set -gx EDITOR code

# Homebrew cask options for local install:
# - Install GUI apps to ~/Applications instead of /Applications (no sudo needed)
# - Store casks in local Homebrew directory instead of system-wide
set -gx HOMEBREW_CASK_OPTS "--appdir=$HOME/Applications --caskroom=$HOME/.homebrew/Caskroom"

# ============================================================
# Tool Integrations
# ============================================================
# direnv - Load environment variables per directory
if command -v direnv >/dev/null
    direnv hook fish | source
end

# mise (formerly rtx) - Runtime version manager
if command -v mise >/dev/null
    mise activate fish | source
end

# ============================================================
# Aliases
# ============================================================
alias lg lazygit
alias gc "git commit"
alias gp "git push"
alias gs "git status"
alias gd "git diff"

# ============================================================
# Fisher Plugins
# ============================================================
# Installed via install.sh:
# - jorgebucaran/fisher (plugin manager)
# - IlanCosman/tide@v6 (prompt)
# - jethrokuan/z (directory jumping)
