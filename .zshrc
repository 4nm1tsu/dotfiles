# Powerlevel10k の instant prompt (起動直後にプロンプトを出す)。.zshrc の先頭付近に置く。
# これより上には、入力を求めるものや出力するものを書かない。
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

#----------------------------------------------------------
# 履歴
#----------------------------------------------------------
if [[ -z $TMUX ]]; then
    export HISTFILE=${HOME}/.zsh_history # 履歴ファイルの保存先
    export HISTSIZE=1000 # メモリに保存される履歴の件数
    export SAVEHIST=100000 # 履歴ファイルに保存される履歴の件数
fi
setopt hist_ignore_dups # 重複を記録しない
setopt EXTENDED_HISTORY # 開始と終了を記録
setopt share_history # historyの共有
setopt hist_reduce_blanks # 余分な空白を削除

#vim keymap
bindkey -v

#----------------------------------------------------------
# PATH と環境変数
#----------------------------------------------------------
if [[ -z $TMUX ]]; then
    export XDG_CONFIG_HOME="$HOME/.config"
    export XDG_CACHE_HOME="$HOME/.cache"
    export GOPATH=$HOME/go
    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$GOPATH/bin:$PATH"
fi

# 言語とCLIツールのバージョン管理 (~/.config/mise/config.toml)
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
else
    echo "'mise' is not installed. Run ~/.dotfiles/bootstrap.sh"
fi

# pnpm のグローバルインストール先
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
    *":$PNPM_HOME:"*) ;;
    *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# flatpak
if command -v flatpak >/dev/null 2>&1; then
    export XDG_DATA_DIRS="$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:$XDG_DATA_DIRS"
fi

# Bitwarden の ssh-agent (使っているマシンだけ)
[[ -S $HOME/.bitwarden-ssh-agent.sock ]] && export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"

#----------------------------------------------------------
# エイリアス・関数
#----------------------------------------------------------
if command -v lsd >/dev/null 2>&1; then
    alias ll='lsd -lga -S'
    alias la='lsd -a'
    alias ls='lsd'
    alias lt='lsd --tree'
else
    echo "'lsd' is not installed."
fi
command -v rg >/dev/null 2>&1 || echo "'ripgrep(rg)' is not installed."

# クリップボードへコピー (OS ごとに切り替え)
clipcopy() {
    if command -v pbcopy >/dev/null 2>&1; then pbcopy
    elif command -v clip.exe >/dev/null 2>&1; then clip.exe
    elif command -v xsel >/dev/null 2>&1; then xsel -bi
    else xclip -selection clipboard
    fi
}

function G() {
    [[ $1 ]] && filename=$1 || filename="main.cpp"
    command g++ -g -std=gnu++17 -Wall -Wextra -Wshadow -Wconversion -Wno-sign-conversion -Wfloat-equal -Wno-char-subscripts -ftrapv -fstack-protector-all -fsanitize=address,undefined ./$filename
}

# man page culorize
man() {
    env \
        LESS_TERMCAP_mb=$(printf "\e[1;94m") \
        LESS_TERMCAP_md=$(printf "\e[1;94m") \
        LESS_TERMCAP_me=$(printf "\e[0m") \
        LESS_TERMCAP_se=$(printf "\e[0m") \
        LESS_TERMCAP_so=$(printf "\e[1;44;33m") \
        LESS_TERMCAP_ue=$(printf "\e[0m") \
        LESS_TERMCAP_us=$(printf "\e[1;35m") \
        man "$@"
}

#----------------------------------------------------------
# fzf
#----------------------------------------------------------
if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh) # Ctrl-R / Ctrl-T / Alt-C
    export RUNEWIDTH_EASTASIAN=0
    if command -v bat >/dev/null 2>&1; then
        export FZF_DEFAULT_OPTS="--height 80% --layout=reverse --border --inline-info --preview 'bat --color=always --style=header,grid --line-range :100 {}'"
    else
        export FZF_DEFAULT_OPTS="--height 80% --layout=reverse --border --inline-info --preview 'head -100 {}'"
    fi
    if command -v rg >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
    fi
else
    echo "'fzf' is not installed."
fi
#git branch
alias -g B='`git branch --all | grep -v HEAD | fzf -m --preview "" | sed "s/.* //" | sed "s#remotes/[^/]*/##"`'
#file alias
alias -g F='"`fzf`"'
#cd
fcd() {
    local dir
    dir=$(find ${1:-.} -path '*/\.*' -prune \
        -o -type d -print 2> /dev/null | fzf +m --preview 'ls -al {} | head -200') &&
        cd "$dir"
}

alias glNoGraph='git log --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr% C(auto)%an" "$@"'
_gitLogLineToHash="echo {} | grep -o '[a-f0-9]\{7\}' | head -1"
_viewGitLogLine="$_gitLogLineToHash | xargs -I % sh -c 'git show --color=always % | delta'"

# fcoc_preview - checkout git commit with previews
fcoc() {
    local commit
    commit=$( glNoGraph |
        fzf --no-sort --reverse --tiebreak=index --no-multi \
        --ansi --preview="$_viewGitLogLine" ) &&
        git checkout $(echo "$commit" | sed "s/ .*//")
}

# fco - checkout git branch/tag
fco() {
    local tags branches target
    branches=$(
        git --no-pager branch --all \
            --format="%(if)%(HEAD)%(then)%(else)%(if:equals=HEAD)%(refname:strip=3)%(then)%(else)%1B[0;34;1mbranch%09%1B[m%(refname:short)%(end)%(end)" \
        | sed '/^$/d') || return
    tags=$(
        git --no-pager tag | awk '{print "\x1b[35;1mtag\x1b[m\t" $1}') || return
    target=$(
        (echo "$branches"; echo "$tags") |
        fzf --no-hscroll --no-multi -n 2 \
            --ansi) || return
    git checkout $(awk '{print $2}' <<<"$target" )
}

# fshow_preview - git commit browser with previews
fshow() {
    glNoGraph |
        fzf --no-sort --reverse --tiebreak=index --no-multi \
        --ansi --preview="$_viewGitLogLine" \
        --header "enter to view, alt-y to copy hash" \
        --bind "enter:execute:$_viewGitLogLine   | less -R" \
        --bind "alt-y:execute:$_gitLogLineToHash | clipcopy"
}

#----------------------------------------------------------
# zsh プラグイン (zinit)
#----------------------------------------------------------
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Installation successful.%f%b" || \
        print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# プロンプトはすぐ読む
zinit ice depth=1; zinit light romkatv/powerlevel10k

# ほかはプロンプトを出した後に読む (turbo)。起動を遅くしていた compinit もここで行う。
# compinit -C は補完の一覧 (~/.zcompdump) を作り直さない。補完が増えたら: rm ~/.zcompdump* && exec zsh
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
zinit wait lucid light-mode for \
    atinit"ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay" \
        zsh-users/zsh-syntax-highlighting \
    blockf atpull'zinit creinstall -q .' \
        zsh-users/zsh-completions \
    atload'!_zsh_autosuggest_start' \
        zsh-users/zsh-autosuggestions

#----------------------------------------------------------
# 長いコマンドが終わったらデスクトップ通知 (bin/notify)
#----------------------------------------------------------
NOTIFY_MIN_SECONDS=10 # これ以上かかったら通知
# 画面に張り付いて使うコマンドは通知しない
NOTIFY_IGNORE='(nvim|vim|vi|less|man|ssh|tmux|claude|top|htop|btop|fzf|watch|psql|python|python3|node|irb|lazygit)'
zmodload zsh/datetime
typeset -g _notify_start= _notify_cmd=
_notify_preexec() { _notify_start=$EPOCHREALTIME; _notify_cmd=$1 }
_notify_precmd() {
    local st=$? sec
    [[ -n $_notify_start ]] || return 0
    sec=$(( EPOCHREALTIME - _notify_start )); _notify_start=
    (( sec >= NOTIFY_MIN_SECONDS )) || return 0
    [[ ${${(z)_notify_cmd}[1]} == ${~NOTIFY_IGNORE} ]] && return 0
    command -v notify >/dev/null || return 0
    if (( st )); then
        notify "✘ 失敗 (exit $st, ${sec%.*}s)" "$_notify_cmd" &!
    else
        notify "✔ 完了 (${sec%.*}s)" "$_notify_cmd" &!
    fi
}
autoload -Uz add-zsh-hook
add-zsh-hook preexec _notify_preexec
add-zsh-hook precmd _notify_precmd

# Alacritty を開いたら tmux に入る（サーバーが落ちていれば tmux-claude が前回の構成を復元する）
if [[ -z $TMUX && -n $ALACRITTY_WINDOW_ID && -t 0 && -t 1 ]] && command -v tmux >/dev/null; then
    exec tmux new-session -A -s 0
fi

# プロンプト (p10k configure で作り直すか ~/.p10k.zsh を編集)
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
