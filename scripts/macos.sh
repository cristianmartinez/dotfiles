#!/usr/bin/env bash
# macOS system preferences configuration
set -euo pipefail

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/utils.sh"

green "Configuring macOS system preferences..."

# -----------------------------------------------------
# Dock Settings
# -----------------------------------------------------
green "Configuring Dock..."

# Enable auto-hide
defaults write com.apple.dock autohide -bool true

# Set icon size to 24 pixels
defaults write com.apple.dock tilesize -int 24

# Enable magnification
defaults write com.apple.dock magnification -bool true

# Set magnification size to 75 pixels
defaults write com.apple.dock largesize -int 84

# Position on screen: bottom
defaults write com.apple.dock orientation -string "bottom"

# Hot corner bottom-right: Start Screen Saver (14)
defaults write com.apple.dock wvous-br-corner -int 14

yellow "Dock settings applied"

# -----------------------------------------------------
# Finder Settings
# -----------------------------------------------------
green "Configuring Finder..."

# Show all filename extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Show hidden files by default
defaults write com.apple.finder AppleShowAllFiles -bool true

# Show path bar
defaults write com.apple.finder ShowPathbar -bool true

# Show status bar
defaults write com.apple.finder ShowStatusBar -bool true

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

yellow "Finder settings applied"

# -----------------------------------------------------
# Screenshots
# -----------------------------------------------------
green "Configuring screenshots..."

# Save screenshots to ~/Pictures/Screenshots
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"

# Save screenshots in PNG format
defaults write com.apple.screencapture type -string "png"

yellow "Screenshot settings applied"

# -----------------------------------------------------
# Keyboard & Trackpad
# -----------------------------------------------------
green "Configuring keyboard and trackpad..."

# Enable full keyboard access for all controls (e.g. enable Tab in modal dialogs)
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Disable press-and-hold for keys in favor of key repeat
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# Set fast keyboard repeat rate
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Change Spotlight keyboard shortcut to Alt+Space (Option+Space)
# 64 = Show Spotlight search, 1572864 = Option modifier (2^20 + 2^19)
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 "
  <dict>
    <key>enabled</key><true/>
    <key>value</key><dict>
      <key>type</key><string>standard</string>
      <key>parameters</key>
      <array>
        <integer>32</integer>
        <integer>49</integer>
        <integer>524288</integer>
      </array>
    </dict>
  </dict>
"

yellow "Keyboard and trackpad settings applied"

# -----------------------------------------------------
# Security & Privacy
# -----------------------------------------------------
green "Configuring security settings..."

# Require password immediately after sleep or screen saver begins
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

# Enable Firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on 2>/dev/null || true

# Enable stealth mode (don't respond to ping)
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on 2>/dev/null || true

# Disable remote login (SSH server)
sudo systemsetup -setremotelogin off 2>/dev/null || true

# Disable guest user
sudo defaults write /Library/Preferences/com.apple.loginwindow GuestEnabled -bool false 2>/dev/null || true

yellow "Security settings applied"

# -----------------------------------------------------
# Apply Changes
# -----------------------------------------------------
green "Restarting affected applications..."

# Restart Dock, Finder, and SystemUIServer to apply changes
killall Dock
killall Finder
killall SystemUIServer

green "✅ macOS preferences configured!"
yellow "Some changes may require a logout/restart to take full effect"