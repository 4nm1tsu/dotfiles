# すべての zsh (対話でないものも) で読まれる。PATH の土台だけ置く。

# Homebrew (macOS)。brew で入れた zsh / tmux / bash を標準のものより優先する
if [[ -x /opt/homebrew/bin/brew ]]; then
    export HOMEBREW_PREFIX=/opt/homebrew
    path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
fi

# Rust (cargo) を入れているマシンだけ
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
