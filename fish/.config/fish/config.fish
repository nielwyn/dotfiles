fish_add_path -g $HOME/.local/bin $HOME/go/bin $HOME/.bun/bin $HOME/.local/share/nvm/v26.14.0/bin
set -gx EDITOR /usr/bin/nvim
set -gx VISUAL /usr/bin/nvim
set -gx SUDO_EDITOR /usr/bin/nvim

if status is-interactive
    # everforest dark medium palette
    set -g fish_color_normal d3c6aa
    set -g fish_color_command 7fbbb3
    set -g fish_color_keyword e67e80
    set -g fish_color_quote a7c080
    set -g fish_color_redirection d699b6
    set -g fish_color_end dbbc7f
    set -g fish_color_error e67e80
    set -g fish_color_param d3c6aa
    set -g fish_color_comment 859289
    set -g fish_color_operator 83c092
    set -g fish_color_escape e69875
    set -g fish_color_autosuggestion 475258
    set -g fish_color_selection --background=475258
    set -g fish_color_search_match --background=475258
    set -g fish_color_option d3c6aa
    set -g fish_color_valid_path --underline
    set -g fish_pager_color_prefix dbbc7f --bold
    set -g fish_pager_color_completion d3c6aa
    set -g fish_pager_color_description 859289
    set -g fish_pager_color_progress 859289 --background=343f44

    set -gx FZF_DEFAULT_OPTS "--height 40% --layout=reverse --border"
    set -gx FZF_CTRL_T_COMMAND 'fd --type f --hidden --exclude .git'
    set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --exclude .git'
    set -gx FZF_CTRL_T_OPTS "--preview 'bat -n --color=always {}'"
    fzf --fish | source

    alias v nvim
    alias lg lazygit
    alias lsql lazysql
end
