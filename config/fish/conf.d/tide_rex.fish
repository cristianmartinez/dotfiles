# Rex only. Load after tide.fish, including in Tide's background Fish process.
test "$TERM_PROGRAM" = rex; or return

if status is-interactive
    set -g fish_greeting
    set -q BAT_THEME; or set -gx BAT_THEME 'Catppuccin Mocha'
    fish_config theme choose catppuccin-mocha --color-theme=dark
    set -g fish_color_autosuggestion 858ba5
else if not set -q fish_key_bindings
    # Tide otherwise renders a vi normal-mode badge for Fish's default bindings.
    set -g fish_key_bindings fish_default_key_bindings
end

# Keep Tide's existing items and transient prompt. Separate the two sides with air.
set -g tide_prompt_icon_connection ' '
set -g tide_prompt_add_newline_before true
set -g tide_left_prompt_prefix ''
set -g tide_left_prompt_suffix ''
set -g tide_right_prompt_prefix ''
set -g tide_right_prompt_suffix ''
set -g tide_left_prompt_separator_diff_color ''
set -g tide_right_prompt_separator_diff_color ''
set -g tide_character_color 94e2d5
set -g tide_character_color_failure f38ba8

set -g tide_os_icon ''
set -g tide_os_color 1e1e2e
set -g tide_os_bg_color b4befe
set -g tide_pwd_icon ''
set -g tide_pwd_icon_home ''
set -g tide_pwd_icon_unwritable ''
set -g tide_pwd_bg_color 313244
set -g tide_pwd_color_anchors 89b4fa
set -g tide_pwd_color_dirs cdd6f4
set -g tide_pwd_color_truncated_dirs a6adc8

set -g tide_git_icon ''
set -g tide_git_bg_color 252638
set -g tide_git_bg_color_unstable 3a3042
set -g tide_git_bg_color_urgent 492c40
set -g tide_git_color_branch cba6f7
set -g tide_git_color_staged a6e3a1
set -g tide_git_color_dirty fab387
set -g tide_git_color_untracked f9e2af
set -g tide_git_color_upstream 89dceb
set -g tide_git_color_stash f5c2e7
set -g tide_git_color_conflicted f38ba8
set -g tide_git_color_operation f38ba8

for item in $tide_right_prompt_items
    set -g tide_{$item}_bg_color 313244
    set -g tide_{$item}_color cdd6f4
end
set -g tide_status_bg_color_failure f38ba8
set -g tide_status_color_failure 1e1e2e
set -g tide_status_color a6e3a1
set -g tide_context_color_default cdd6f4
set -g tide_context_color_root f38ba8
set -g tide_context_color_ssh 89dceb
set -g tide_jobs_icon ''
set -g tide_cmd_duration_icon ''
set -g tide_cmd_duration_color f9e2af
set -g tide_node_icon ''
set -g tide_node_color a6e3a1
set -g tide_python_color 89dceb
set -g tide_bun_color f5e0dc
set -g tide_rustc_icon ''
set -g tide_rustc_color fab387
set -g tide_go_icon ''
set -g tide_go_color 89dceb
set -g tide_time_format '%H:%M'
set -g tide_time_color bac2de
