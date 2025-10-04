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
│   └── fish/
│       ├── config.fish     # Fish shell configuration
│       └── functions/      # Custom Fish functions
└── script/                 # Additional utility scripts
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

## Notes

- Homebrew is installed locally to `~/.homebrew` (not system-wide)
- Applications install to `~/Applications`
- Fish configuration is symlinked (changes here reflect immediately)
