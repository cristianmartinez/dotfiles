# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

Personal macOS dotfiles for automated development environment setup. Installs Homebrew with the official installer, configures Fish shell, and sets up development tools.

## Architecture

### Modular Installation System

Installation is split into independent, idempotent scripts:

```
install.sh              # Orchestrator - runs selected scripts in order
scripts/
  ├── utils.sh         # Shared functions (green, yellow, red) and vars (DOTFILES_DIR)
  ├── preflight.sh     # Pre-flight checks (Command Line Tools, connectivity)
  ├── homebrew.sh      # Homebrew bootstrap + brew bundle
  ├── shell.sh         # Shell setup: Zsh (symlinks), Bash (annotated blocks)
  ├── git.sh           # Git multi-profile setup (prompts for profiles, creates folders)
  ├── claude.sh        # Claude Code config symlinks (CLAUDE.md, settings.json, skills/)
  ├── fish.sh          # Fish shell + Fisher + plugins + set as default
  ├── mise.sh          # Node.js installation via mise
  └── macos.sh         # macOS system preferences (opt-in via --with-macos)
```

**Key principles:**
- Each script sources `scripts/utils.sh` for shared utilities
- Scripts can be run independently: `./scripts/fish.sh`
- Default install: `./install.sh` (runs setup scripts, skips macOS preferences)
- Safer first pass: `./install.sh --core` (skips Git profile prompts and macOS preferences)
- macOS preferences are opt-in: `./install.sh --with-macos`
- All scripts use `set -euo pipefail` for safety

### Annotated Configuration Blocks

Shell profiles use marked blocks for idempotent updates:

```bash
#=== Dotfiles: Homebrew ===
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi
#=== End Dotfiles ===
```

Scripts detect existing blocks and replace content between markers, ensuring safe re-runs.

### Configuration as Templates

**Git config** (multi-profile with shared base):
- Base config (`config/git/gitconfig`) symlinked to `~/.gitconfig-base`
- All profiles include the base config first, then override user identity
- `scripts/git.sh` creates `~/.gitconfig-default` and `~/.gitconfig-{nickname}` for each profile
- Main `~/.gitconfig` includes default profile + `includeIf` conditionals for folder-specific profiles
- Each profile gets its own folder (created if needed) and Git identity
- Editing base config in dotfiles repo affects all profiles immediately

**Zsh config** (`config/zsh/`):
- Symlinked to `~/.zshenv` and `~/.zshrc`
- `zshenv`: Environment setup (PATH, Homebrew, mise, direnv) - loaded by ALL shells
- `zshrc`: Interactive-only settings (aliases, prompt, history, completion)

**Fish config** (`config/fish/`):
- Symlinked (not copied), so edits in repo reflect immediately
- `conf.d/env.fish`: Environment setup (PATH, Homebrew, mise, direnv) - loaded by ALL shells
- `config.fish`: Interactive-only settings (aliases, editor)
- `conf.d/tide.fish`: Tide prompt settings (uses `set -g`, not `set -U`)
- `functions/`: Custom functions (symlinked individually, won't conflict with Fisher)

**Claude Code config** (`config/claude/`):
- Symlinked to `~/.claude/`
- `CLAUDE.md`: Global instructions for all projects
- `settings.json`: Claude Code settings
- `skills/`: Global skills directory
  - Each skill is a subdirectory with `SKILL.md` file
  - Skills extend Claude's capabilities with reusable task modules
  - Invoke with `/skill-name` or let Claude auto-trigger
  - Example: `skills/explain-code/SKILL.md`

### Shell Configuration: Interactive vs Non-Interactive

**Critical concept**: Shells run in two modes with different config loading:

**Zsh loading order:**
| File | Interactive | Non-Interactive (Claude Code, scripts, CI/CD) |
|------|------------|-----------------------------------------------|
| `~/.zshenv` | ✅ Always | ✅ Always |
| `~/.zprofile` | ✅ Login only | ❌ No |
| `~/.zshrc` | ✅ Yes | ❌ No |
| `~/.zlogin` | ✅ Login only | ❌ No |

**Fish loading order:**
| File | Interactive | Non-Interactive (Claude Code, scripts, CI/CD) |
|------|------------|-----------------------------------------------|
| `conf.d/*.fish` | ✅ Always | ✅ Always |
| `config.fish` | ✅ Yes | ❌ No |

**Configuration placement rules:**

**Must be in environment files** (`~/.zshenv`, `conf.d/env.fish`):
- PATH configuration
- Tool activations (mise, direnv, nvm, rbenv, etc.)
- Environment variables (JAVA_HOME, NODE_ENV, etc.)
- Homebrew configuration
- **Anything needed for non-interactive execution**

**Can be in interactive files** (`~/.zshrc`, `config.fish`):
- Aliases
- Prompts (oh-my-zsh, starship, tide, powerlevel10k)
- Key bindings
- Completion settings
- History configuration

**Why this matters:**
- Claude Code's Bash tool executes commands in non-interactive shells
- CI/CD systems use non-interactive shells
- Scripts use non-interactive shells by default
- If mise is only in `~/.zshrc`, commands like `./gradlew` fail with "Unable to locate a Java Runtime"
- Moving mise to `~/.zshenv` makes it work everywhere without workarounds

### Homebrew

- Installs with Homebrew's official installer when `brew` is missing
- Uses `brew shellenv` for the default prefix (`/opt/homebrew` on Apple Silicon, `/usr/local` on Intel)
- `zshenv` runs for every agent command, so it writes out what `brew shellenv zsh` and `direnv hook zsh` print instead of starting them
- Leaves cask app and caskroom locations at Homebrew defaults

## Common Commands

**Default installation:**
```bash
./install.sh
```

**Safer first pass:**
```bash
./install.sh --core
```

**Apply macOS preferences:**
```bash
./install.sh --with-macos
```

**Re-run specific components:**
```bash
./scripts/fish.sh      # Re-setup Fish shell and plugins
./scripts/git.sh       # Reconfigure Git (prompts for user info)
./scripts/homebrew.sh  # Update Homebrew packages from Brewfile
./scripts/claude.sh    # Re-symlink Claude Code settings
```

**Add new packages:**
```bash
# Edit Brewfile, then:
./scripts/homebrew.sh
```

**Update dotfiles:**
```bash
git pull
./install.sh  # Safe to re-run, all scripts are idempotent
```

## Important Implementation Details

### Fish Plugin Management
- Fisher manages plugins in `~/.config/fish/functions/`
- Custom functions symlinked individually (won't conflict with Fisher)
- Tide configuration uses `set -g` (global), not `set -U` (universal)
  - Universal variables persist in `fish_variables` and override `set -g`
  - Dotfiles Tide config should match actual shell settings

### Shell Profile Updates
- **Zsh**: Symlinked approach - `~/.zshenv` and `~/.zshrc` link to `config/zsh/` files
  - Backs up existing files with timestamped `.backup.YYYYMMDD_HHMMSS` suffixes before symlinking
  - Changes in repo reflect immediately (no reinstall needed)
- **Bash**: Annotated block approach (for compatibility)
  - Scripts check for existing blocks before adding
  - `sed -i.bak` creates backups (`.bak` files not cleaned up automatically)
- Profiles sourced after modification to apply immediately in current session

### Git Configuration
- **Base config inheritance**: All profiles extend `~/.gitconfig-base` (symlinked from dotfiles)
- **Default profile**: Prompts for default Git name/email (used for all repos not in specific folders)
- **Folder-specific profiles**: Optional per-folder identities with nickname, path, name, and email
- **Profile structure**:
  - `~/.gitconfig-base` → symlink to `config/git/gitconfig` (aliases, settings)
  - `~/.gitconfig-default` → includes base + default user identity
  - `~/.gitconfig-{nickname}` → includes base + profile-specific user identity
  - `~/.gitconfig` → includes default + conditional includes for folder-specific profiles
- Automatically creates profile folders if they don't exist
- Backs up existing non-symlink `.gitconfig` to `.gitconfig.backup.YYYYMMDD_HHMMSS`
- Interactive prompt: adds profiles one at a time, asks "Add another?" after each

### Pre-flight Checks
- Command Line Tools: Exits with code 0 if installation needed (user must re-run)
- GitHub connectivity: Required for Homebrew installation and Fisher installation

## Modifying Installation Scripts

When editing installation scripts:
1. Source `scripts/utils.sh` at the top
2. Use `green`, `yellow`, `red` for colored output
3. Use `$DOTFILES_DIR` for repository-relative paths
4. Ensure idempotency (safe to run multiple times)
5. End with success message: `green "✅ Component configured!"`
6. Use `set -euo pipefail` for error handling
