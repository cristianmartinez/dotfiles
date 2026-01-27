# Dotfiles

Personal macOS development environment configuration.

## Quick Start

```bash
git clone https://github.com/yourusername/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

## What's Included

### Package Manager
- **Homebrew** (local install at `~/.homebrew`)

### Shell
- **Fish** shell with:
  - **Fisher** plugin manager
  - **Tide** v6 prompt
  - **z** directory jumping

### CLI Tools
- `git`
- `lazygit`
- `direnv`
- `saml2aws`
- `mise` (runtime version manager)

### Claude Code
- Global instructions (`CLAUDE.md`)
- Settings (`settings.json`)
- Global skills (reusable task modules)

### GUI Applications
- Visual Studio Code
- Cursor
- Sublime Text
- 1Password
- Notion
- Docker Desktop
- Raycast
- Google Chrome
- Ghostty (terminal)

### Fonts
- Hack Nerd Font

## Structure

```
.
├── install.sh              # Main installation script
├── Brewfile                # Homebrew dependencies
├── config/
│   ├── fish/
│   │   ├── config.fish     # Fish interactive configuration
│   │   ├── conf.d/
│   │   │   ├── env.fish    # Environment (all shells)
│   │   │   └── tide.fish   # Tide prompt settings
│   │   └── functions/      # Custom Fish functions
│   ├── zsh/
│   │   ├── zshenv          # Zsh environment (all shells)
│   │   └── zshrc           # Zsh interactive configuration
│   ├── git/
│   │   └── gitconfig       # Git base configuration
│   └── claude/             # Claude Code configuration
│       ├── CLAUDE.md       # Global instructions
│       ├── settings.json   # Settings
│       └── skills/         # Global skills
│           └── explain-code/
│               └── SKILL.md
└── scripts/                # Installation scripts
```

## Usage

### Initial Setup
Run `./install.sh` to:
1. Install local Homebrew
2. Install all packages from Brewfile
3. Symlink Fish configuration
4. Install Fisher and plugins
5. Set Fish as default shell
6. Install latest Node.js via mise
7. Configure Git defaults

### Manual Steps
After installation:
1. Restart terminal or run `exec fish`
2. Configure `saml2aws` with your credentials
3. Run `direnv allow` in project directories that use it

### Updating
```bash
cd ~/.dotfiles
git pull
./install.sh
```

## Customization

- **Add CLI tools**: Edit `Brewfile`, add brew entries
- **Add GUI apps**: Edit `Brewfile`, add cask entries
- **Fish config**: Edit `config/fish/config.fish`
- **Fish functions**: Add `.fish` files to `config/fish/functions/`
- **Claude Code skills**: Add new skills to `config/claude/skills/<skill-name>/SKILL.md`

### Creating Custom Claude Code Skills

Skills are reusable task modules that extend Claude's capabilities. To create a new skill:

1. Create a directory: `config/claude/skills/<skill-name>/`
2. Add a `SKILL.md` file with frontmatter and instructions:

```markdown
---
name: my-skill
description: What the skill does and when to use it
user-invocable: true
---

# My Skill Instructions

Detailed instructions for Claude to follow...
```

3. Invoke with `/my-skill` or let Claude auto-trigger based on context
4. Changes reflect immediately (symlinked to `~/.claude/skills/`)

## Shell Configuration Philosophy

### Why Two Config Files Per Shell?

Shells run in two modes:
- **Interactive**: Terminal sessions where you type commands
- **Non-interactive**: Script execution, CI/CD, Claude Code's Bash tool

Most tools (mise, direnv, PATH) must work in BOTH modes to function properly everywhere.

### File Loading Order

**Zsh:**
| File | Interactive | Non-Interactive |
|------|------------|-----------------|
| `~/.zshenv` | ✅ Always | ✅ Always |
| `~/.zshrc` | ✅ Yes | ❌ No |

**Fish:**
| File | Interactive | Non-Interactive |
|------|------------|-----------------|
| `conf.d/*.fish` | ✅ Always | ✅ Always |
| `config.fish` | ✅ Yes | ❌ No |

### What Goes Where

**Environment files** (`~/.zshenv`, `conf.d/env.fish`):
- PATH configuration
- Tool activations (mise, direnv)
- Environment variables
- Anything needed for scripts/Claude Code

**Interactive files** (`~/.zshrc`, `config.fish`):
- Aliases
- Prompts
- Key bindings
- Completion settings

### Why This Matters

Without this separation, commands like `./gradlew` fail in Claude Code with "Unable to locate a Java Runtime" because mise isn't activated in non-interactive shells.

**Result**: Tools work everywhere - terminal, Claude Code, scripts, CI/CD.

## Notes

- Homebrew is installed locally to `~/.homebrew` (not system-wide)
- Applications install to `~/Applications`
- Shell configurations are symlinked (changes in dotfiles reflect immediately)
- Zsh configs: `~/.zshenv` → `config/zsh/zshenv`, `~/.zshrc` → `config/zsh/zshrc`
- Fish configs: `~/.config/fish/` → `config/fish/`
- Claude Code: `~/.claude/` → `config/claude/` (CLAUDE.md, settings.json, skills/)
