if status is-interactive; and set -q TERMTOOL
    set -gx STARSHIP_CONFIG ~/.config/starship/tool.toml
    function starship_transient_prompt_func
        starship module character
    end
    starship init fish | source
    enable_transience

    function fish_greeting
        set -l logo
        test $COLUMNS -lt 76; and set logo --logo none
        fastfetch -c ~/.config/fastfetch/tool.jsonc $logo

        set -l dim (set_color 6b6785)
        set -l normal (set_color normal)
        if command -q zoxide
            set -l dirs (zoxide query -l | string match -v -- $HOME | head -4 | path basename)
            test -n "$dirs"; and echo $dim"jump  "$normal(string join '    ' "z "$dirs)
        end
        set -l failed (systemctl --failed --no-legend | count)
        test $failed -gt 0; and echo (set_color e5c07b)"warn  failed services: $failed, see systemctl --failed"$normal
        set -l tips \
            "→ accepts the grey suggestion, Alt+→ only one word" \
            "Ctrl+R searches your whole history" \
            "fif TEXT searches inside files and opens the match" \
            "pkg NAME finds and installs packages" \
            "fk picks a process to kill" \
            "z part-of-name jumps to a folder you visit" \
            "Alt+S puts sudo in front of the line" \
            "Ctrl+Shift+G copies the output of the last command" \
            "Meta+^ opens a drop-down terminal that remembers" \
            "gb switches git branches from a list" \
            "x file.tar.gz unpacks into its own folder"
        echo $dim"tip   "(random choice $tips)$normal
    end
    set -gx FZF_DEFAULT_OPTS "--height=60% --layout=reverse --border=rounded --info=inline --prompt='❯ ' --pointer='▌' --color=fg:7,bg:-1,hl:16,fg+:15,bg+:0,hl+:16,border:8,prompt:16,pointer:16,marker:16,info:8,header:8"
    set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --exclude .git"
    set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -gx FZF_ALT_C_COMMAND "fd --type d --hidden --exclude .git"
    fzf --fish | source

    set -l accent (string match -r '^16=(.*)' < ~/.config/foot/tool-colors.ini)[2]
    set -g fish_color_command $accent --bold
    set -g fish_color_keyword $accent --bold
    set -g fish_color_param c8c3e0
    set -g fish_color_option c792ea
    set -g fish_color_quote 98c379
    set -g fish_color_redirection 70c0ca
    set -g fish_color_operator 70c0ca
    set -g fish_color_end c792ea
    set -g fish_color_error e06c75
    set -g fish_color_comment 6b6785
    set -g fish_color_autosuggestion 6b6785
    set -g fish_color_valid_path --underline
    set -g fish_color_search_match --background=2a2640
    set -g fish_pager_color_prefix $accent --bold
    set -g fish_pager_color_completion c8c3e0
    set -g fish_pager_color_description 6b6785
    set -g fish_pager_color_selected_background --background=2a2640

    set -gx EZA_COLORS "di=1;38;5;16:da=38;5;8:uu=38;5;8:gu=38;5;8"
    set -gx BAT_THEME ansi

    alias ls "eza --icons=auto --group-directories-first"
    alias ll "eza -lah --icons=auto --git --group-directories-first"
    alias lt "eza --tree --level=2 --icons=auto --git-ignore"
    alias lg lazygit

    function y
        set -l f (mktemp)
        yazi $argv --cwd-file=$f
        set -l d (cat $f)
        rm -f $f
        test -d "$d"; and cd $d
    end
    function x
        set -l dir (string replace -r '\.(tar\.(gz|xz|zst|bz2)|tgz|tar|zip|7z|rar)$' '' -- (path basename $argv[1]))
        mkdir $dir; and bsdtar -xf $argv[1] -C $dir; and cd $dir
    end
    function gb
        set -l b (git branch --all --sort=-committerdate --format='%(refname:short)' | string match -v origin | fzf --preview 'git log --oneline --color=always -20 {}')
        test -n "$b"; and git switch (string replace -r '^origin/' '' -- $b)
    end
    function fif
        set -l hit (rg --line-number --no-heading --color=always --smart-case -- "$argv" | fzf --ansi --delimiter : --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' --preview-window 'right,60%,+{2}/2')
        set -l part (string split -m2 : -- $hit)
        if test -n "$part[1]"
            set -l editor $EDITOR nano
            $editor[1] +$part[2] $part[1]
        end
    end
    function pkg
        set -l names (pacman -Slq | fzf -m --query="$argv" --preview 'pacman -Si {}')
        test -n "$names"; and sudo pacman -S --needed $names
    end
    function fk
        set -l pids (ps -u $USER -o pid=,%cpu=,%mem=,args= --sort=-%cpu | fzf -m --header 'Tab marks, Enter kills' | string trim | string split -f1 ' ')
        test -n "$pids"; and kill $pids
    end
    function mkcd
        mkdir -p $argv[1]; and cd $argv[1]
    end

    abbr -a gst git status -sb
    abbr -a ga git add
    abbr -a gcm --set-cursor 'git commit -m "%"'
    abbr -a gd git diff
    abbr -a gl git log --oneline --graph --decorate -20
    abbr -a gp git push
    abbr -a up sudo pacman -Syu

    set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always --icons=always {}'"
    if command -q delta
        set -gx GIT_PAGER "delta --line-numbers --navigate --syntax-theme=ansi"
    end

    if command -q zoxide
        zoxide init fish | source
    end
    if command -q bat
        alias cat "bat -pp"
        set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
        set -gx FZF_CTRL_T_OPTS "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
    end

    function notify_done --on-event fish_postexec
        set -l code $status
        if test $CMD_DURATION -gt 20000
            set -l title Done
            test $code -ne 0; and set title "Failed ($code)"
            printf '\e]777;notify;%s;%s\e\\' $title (string replace -a ';' ' ' -- $argv[1] | string join ' ')
        end
    end
end
