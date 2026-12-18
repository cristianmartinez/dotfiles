# Override the default Tide prompt only in interactive Rex shells.
status is-interactive; or return
test "$TERM_PROGRAM" = rex; or return

set -g fish_greeting
set -q BAT_THEME; or set -gx BAT_THEME 'Catppuccin Mocha'
fish_config theme choose catppuccin-mocha --color-theme=dark
set -g fish_color_autosuggestion 858ba5

# Keep Tide available while installing or updating dependencies.
if type -q starship; and test -r "$HOME/.config/rex/starship.toml"
    set -gx STARSHIP_CONFIG "$HOME/.config/rex/starship.toml"
    starship init fish | source
end
