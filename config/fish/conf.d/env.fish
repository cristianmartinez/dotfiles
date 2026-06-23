# Fish Environment Configuration
# Loaded by ALL Fish shells (interactive + non-interactive)
# This ensures tools work in terminal, Claude Code, scripts, and CI/CD

# ============================================================
# PATH Configuration
# ============================================================
set -gx PATH $HOME/.local/bin $PATH

if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
else if test -x /usr/local/bin/brew
    /usr/local/bin/brew shellenv | source
end

# ============================================================
# Environment Variables
# ============================================================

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
