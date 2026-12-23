#----------------------------------------------------------
# Alacritty を開いたら tmux に入る。ほかの設定を読む前に置き換える
# セッション 0 を誰も見ていなければそこに入り、もう開いていれば新しいセッションを作る
#----------------------------------------------------------
if [[ -z $TMUX && -n $ALACRITTY_WINDOW_ID && -t 0 && -t 1 ]] && (( $+commands[tmux] )); then
    # tmux のサーバーはログアウトしても残る (Linger) が、XAUTHORITY はログインのたびに変わる。
    # 手元で開いたときに渡し直さないと、再ログイン後にクリップボードへコピーできなくなる (.tmux.conf の update-environment も参照)
    [[ -n $DISPLAY ]] && tmux set-environment -g DISPLAY "$DISPLAY" 2>/dev/null
    [[ -n $XAUTHORITY ]] && tmux set-environment -g XAUTHORITY "$XAUTHORITY" 2>/dev/null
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

# git の一覧を fzf で選んでコマンドラインに入れる (fzf-git.sh。プラグインの章で読み込む)。fcd の代わりは Alt-C
#   Ctrl-G に続けて: Ctrl-B ブランチ / Ctrl-H コミット / Ctrl-F 変更ファイル / Ctrl-T タグ
#                    Ctrl-R リモート / Ctrl-S stash / Ctrl-W worktree / Ctrl-L reflog / ? で一覧

#----------------------------------------------------------
# プロンプト (~/.p10k.zsh。作り直すなら p10k configure)
#----------------------------------------------------------
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
