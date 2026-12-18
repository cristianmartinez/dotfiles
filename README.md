# Dotfiles

Personal macOS development environment configuration.

## Quick Start

```bash
git clone https://github.com/cristianmartinez/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

For a first pass that skips Git profile prompts and macOS preference changes:

```bash
./install.sh --core
```

### Rex and Fish on another Mac

The default and `--core` installs include Rex and Fish. For just the terminal setup, use macOS 15 or later with Homebrew and the Xcode Command Line Tools installed. From the cloned repository, run

```bash
brew install fish bat starship
brew install --cask rex-app font-jetbrains-mono-nerd-font
./scripts/fish.sh
./scripts/rex.swift
```

Open Rex after setup, or quit and reopen it if already running. Start a new tab with **⌘T** to load the updated Fish configuration in a fresh shell. For an existing idle shell, run `exec fish -l`.

Rex uses **Merino Dark** with JetBrains Mono Nerd Font Mono at **12 pt** and standard line spacing. The Fish prompt uses Starship’s **Catppuccin Powerline** preset with a 24-hour clock, Git status and command duration. Fish syntax highlighting and `bat` use Catppuccin Mocha. Other terminals keep Tide.

Edit [config/rex/starship.toml](config/rex/starship.toml) to customize the prompt. The Fish installer links it to `~/.config/rex/starship.toml`, backing up any existing regular file there. Your global Starship configuration stays separate.

`scripts/rex.swift` updates only the appearance, dark theme selection and typography in Rex’s macOS preferences. Imported themes, sessions and hosts stay intact. Use `--no-rex` to skip this step. The Fish configuration still installs unless you pass `--no-fish`.

## What's Included

### Package Manager
- **Homebrew** (default install location: `/opt/homebrew` on Apple Silicon, `/usr/local` on Intel)

### Shell
- **Fish** shell with:
  - **Fisher** plugin manager
  - **Starship** in Rex and **Tide** v6 in other terminals
  - **z** directory jumping

### CLI Tools
- `git`
- `lazygit`
- `direnv`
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
- Rex (terminal)
- Ghostty (terminal)

### Fonts
- JetBrains Mono Nerd Font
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
│   │   │   ├── tide.fish   # Tide prompt settings
│   │   │   └── tide_rex.fish # Rex colors and prompt overrides
│   │   └── functions/      # Custom Fish functions
│   ├── rex/
│   │   └── starship.toml   # Catppuccin Powerline prompt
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
1. Install Homebrew if needed
2. Install all packages from Brewfile
3. Symlink Fish configuration
4. Install Fisher and plugins
5. Set Fish as default shell and configure Rex appearance
6. Install latest Node.js via mise
7. Configure Git defaults

macOS preference changes are skipped by default. Run `./install.sh --with-macos` when you want to apply Dock, Finder, keyboard, screenshot, and security settings.

### Install Options

```bash
./install.sh --core          # Skip Git profile prompts and macOS preferences
./install.sh --with-macos    # Also apply macOS system preferences
./install.sh --no-git        # Skip Git profile setup
./install.sh --no-fish       # Skip Fish setup and default shell change
./install.sh --no-rex        # Skip Rex preferences (casks still install)
./install.sh --no-homebrew   # Skip Homebrew and Brewfile packages
```

### Manual Steps
After installation:
1. Restart terminal or run `exec fish`
2. Run `direnv allow` in project directories that use it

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

- Homebrew uses the official default install location
- Applications install to Homebrew's default cask location
- Shell configurations are symlinked (changes in dotfiles reflect immediately)
- Existing config files are backed up with timestamped `.backup.YYYYMMDD_HHMMSS` suffixes
- Zsh configs: `~/.zshenv` → `config/zsh/zshenv`, `~/.zshrc` → `config/zsh/zshrc`
- Fish configs: `~/.config/fish/` → `config/fish/`
- Claude Code: `~/.claude/` → `config/claude/` (CLAUDE.md, settings.json, skills/)
