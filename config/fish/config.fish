# Fish Shell Interactive Configuration
# Only loaded for interactive shells
# For environment variables and tool paths, see conf.d/env.fish

# ============================================================
# Interactive Environment Variables
# ============================================================
set -gx EDITOR code

# ============================================================
# Aliases (Interactive only)
# ============================================================
alias lg lazygit
alias gc "git commit"
alias gp "git push"
alias gs "git status"
alias gd "git diff"
alias gco "git checkout"
alias gpl "git pull"

# ============================================================
# Fisher Plugins
# ============================================================
# Installed via install.sh:
# - jorgebucaran/fisher (plugin manager)
# - IlanCosman/tide@v6 (prompt)
# - jethrokuan/z (directory jumping)

# Note: PATH, Homebrew config, mise, and direnv are now in conf.d/env.fish
# This ensures they work in ALL shells (interactive + non-interactive)
