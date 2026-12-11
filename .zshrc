#----------------------------------------------------------
# Alacritty を開いたら tmux に入る。ほかの設定を読む前に置き換える
# セッション 0 を誰も見ていなければそこに入り、もう開いていれば新しいセッションを作る
#----------------------------------------------------------
if [[ -z $TMUX && -n $ALACRITTY_WINDOW_ID && -t 0 && -t 1 ]] && (( $+commands[tmux] )); then
    if (( $(tmux display-message -p -t 0 '#{session_attached}' 2>/dev/null || echo 0) > 0 )); then
        exec tmux new-session
    else
        exec tmux new-session -A -s 0
    fi
fi

# Powerlevel10k の instant prompt (起動直後にプロンプトを出す)。
# これより上に、入力を求めるものや画面に出力するものを書かない。
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

#----------------------------------------------------------
# シェルのオプションと履歴
#----------------------------------------------------------
HISTFILE=$HOME/.zsh_history
HISTSIZE=100000 # メモリに持つ件数
SAVEHIST=100000 # ファイルに残す件数
setopt hist_ignore_dups   # 直前と同じコマンドは記録しない
setopt extended_history   # 実行時刻と所要時間も記録
setopt share_history      # ほかのシェルと履歴を共有
setopt hist_reduce_blanks # 余分な空白を詰める

bindkey -v # vi キーバインド

#----------------------------------------------------------
# 環境変数と PATH
#----------------------------------------------------------
export XDG_CONFIG_HOME=$HOME/.config
export XDG_CACHE_HOME=$HOME/.cache
export GOPATH=$HOME/go
export PNPM_HOME=$HOME/.local/share/pnpm # pnpm のグローバルインストール先

# 重複を除く (tmux の中で読み直しても PATH が伸びない)。
# Homebrew (macOS) は .zshenv でも足しているが、/etc/zprofile (path_helper) が後ろに回すのでここで前に戻す
typeset -U path
path=($HOME/.local/bin /opt/homebrew/{bin,sbin,opt/libpq/bin}(N/) $PNPM_HOME $HOME/.cargo/bin $GOPATH/bin $path)

# flatpak のアプリをランチャーに出す (未設定なら標準の場所も残す)
if (( $+commands[flatpak] )); then
    export XDG_DATA_DIRS="$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
fi

# Bitwarden の ssh-agent (使っているマシンだけ)
[[ -S $HOME/.bitwarden-ssh-agent.sock ]] && export SSH_AUTH_SOCK=$HOME/.bitwarden-ssh-agent.sock

# 言語と CLI ツール (~/.config/mise/config.toml)。無いマシンでは ~/.dotfiles/bootstrap.sh を実行する
(( $+commands[mise] )) && eval "$(mise activate zsh)"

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
        zsh-users/zsh-autosuggestions \
    has'fzf' \
        junegunn/fzf-git.sh # Ctrl-G Ctrl-B ブランチ / Ctrl-H コミット / Ctrl-F ファイル / Ctrl-S stash ... (fzf の章も参照)

#----------------------------------------------------------
# エイリアスと関数
#----------------------------------------------------------
if (( $+commands[lsd] )); then
    alias ls='lsd'
    alias ll='lsd -lga -S'
    alias la='lsd -a'
    alias lt='lsd --tree'
fi

# クリップボードへコピー (OS ごとに切り替え)
clipcopy() {
    if (( $+commands[pbcopy] )); then pbcopy
    elif (( $+commands[clip.exe] )); then clip.exe
    elif (( $+commands[xsel] )); then xsel -bi
    else xclip -selection clipboard
    fi
}

# man を色付きで
man() {
    env \
        LESS_TERMCAP_mb=$'\e[1;94m' \
        LESS_TERMCAP_md=$'\e[1;94m' \
        LESS_TERMCAP_me=$'\e[0m' \
        LESS_TERMCAP_se=$'\e[0m' \
        LESS_TERMCAP_so=$'\e[1;44;33m' \
        LESS_TERMCAP_ue=$'\e[0m' \
        LESS_TERMCAP_us=$'\e[1;35m' \
        man "$@"
}

#----------------------------------------------------------
# fzf
#----------------------------------------------------------
if (( $+commands[fzf] )); then
    source <(fzf --zsh) # Ctrl-R 履歴 / Ctrl-T ファイル / Alt-C ディレクトリ移動
    export RUNEWIDTH_EASTASIAN=0
    if (( $+commands[bat] )); then
        export FZF_DEFAULT_OPTS="--height 80% --layout=reverse --border --inline-info --preview 'bat --color=always --style=header,grid --line-range :100 {}'"
    else
        export FZF_DEFAULT_OPTS="--height 80% --layout=reverse --border --inline-info --preview 'head -100 {}'"
    fi
    (( $+commands[rg] )) && export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
fi

# git の一覧を fzf で選んでコマンドラインに入れる (fzf-git.sh。プラグインの章で読み込む)
#   Ctrl-G に続けて: Ctrl-B ブランチ / Ctrl-H コミット / Ctrl-F 変更ファイル / Ctrl-T タグ
#                    Ctrl-R リモート / Ctrl-S stash / Ctrl-W worktree / Ctrl-L reflog / ? で一覧
# B: ブランチを fzf で選んで展開 (例: git checkout B) / F: ファイルを fzf で選んで展開
# どちらもグローバルエイリアスなので、コマンド中の単独の B / F はどこでも展開される
alias -g B='`git branch --all | grep -v HEAD | fzf -m --preview "" | sed "s/.* //" | sed "s#remotes/[^/]*/##"`'
alias -g F='"`fzf`"'

# fcd: サブディレクトリを fzf で選んで移動
fcd() {
    local dir
    dir=$(find ${1:-.} -path '*/\.*' -prune \
        -o -type d -print 2> /dev/null | fzf +m --preview 'ls -al {} | head -200') &&
        cd "$dir"
}

# git log を 1 行ずつ (fzf の入力用)
glNoGraph() {
    git log --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr% C(auto)%an" "$@"
}
_gitLogLineToHash="echo {} | grep -o '[a-f0-9]\{7\}' | head -1"
_viewGitLogLine="$_gitLogLineToHash | xargs -I % sh -c 'git show --color=always % | delta'"

# fcoc: コミットを選んで checkout
fcoc() {
    local commit
    commit=$( glNoGraph |
        fzf --no-sort --reverse --tiebreak=index --no-multi \
        --ansi --preview="$_viewGitLogLine" ) &&
        git checkout $(echo "$commit" | sed "s/ .*//")
}

# fco: ブランチ / タグを選んで checkout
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

# fshow: コミットを眺める (Enter で表示 / Alt-y でハッシュをコピー)
fshow() {
    glNoGraph |
        fzf --no-sort --reverse --tiebreak=index --no-multi \
        --ansi --preview="$_viewGitLogLine" \
        --header "enter to view, alt-y to copy hash" \
        --bind "enter:execute:$_viewGitLogLine   | less -R" \
        --bind "alt-y:execute:$_gitLogLineToHash | clipcopy"
}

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
    (( $+commands[notify] )) || return 0
    if (( st )); then
        notify "✘ 失敗 (exit $st, ${sec%.*}s)" "$_notify_cmd" &!
    else
        notify "✔ 完了 (${sec%.*}s)" "$_notify_cmd" &!
    fi
}
autoload -Uz add-zsh-hook
add-zsh-hook preexec _notify_preexec
add-zsh-hook precmd _notify_precmd

#----------------------------------------------------------
# プロンプト (~/.p10k.zsh。作り直すなら p10k configure)
#----------------------------------------------------------
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
