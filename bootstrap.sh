#!/usr/bin/env bash
# 新しいマシンの開発環境をまとめて整える(macOS / Linux / WSL。何度実行してもよい)
#
#   git clone https://github.com/4nm1tsu/dotfiles.git ~/.dotfiles && ~/.dotfiles/bootstrap.sh
#
# 1. OS のパッケージ(シェル、tmux、ビルドツールなど mise で入れないもの)
# 2. dotfiles のリンク (install.sh)
# 3. mise で言語と CLI ツール (mise/config.toml)
# 4. tmux / zsh / Neovim のプラグインと LSP
set -euo pipefail
DOT=~/.dotfiles
step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

step 'OS packages'
if [ "$(uname -s)" = Darwin ]; then
  command -v brew >/dev/null || { echo 'Homebrew を先に入れてください: https://brew.sh' >&2; exit 1; }
  # bash: tmux-claude-restore が bash 4+ を使う(macOS 標準は 3.2)
  # libpq: psql (keg-only なので .zshrc で PATH に足している)。sqlite3 は macOS に最初からある
  brew install zsh tmux git bash libpq
  [ -d /Applications/Alacritty.app ] || brew install --cask alacritty
elif command -v apt-get >/dev/null; then
  sudo apt-get update
  # build-essential など: tree-sitter パーサー、avante、ruby のビルド用 / xsel: クリップボード / postgresql-client: dadbod / libnotify-bin: notify-send (bin/notify)
  # sqlite3: dadbod の SQLite 接続 / sshfs: remote-sshfs.nvim
  sudo apt-get install -y zsh tmux git curl unzip build-essential pkg-config xsel postgresql-client libnotify-bin sqlite3 sshfs \
    libssl-dev libyaml-dev zlib1g-dev libffi-dev libreadline-dev
else
  echo 'apt / brew が見つからないので OS パッケージは手動で入れてください(zsh tmux git curl unzip make cc)' >&2
fi

step 'dotfiles のリンク'
"$DOT/install.sh"

step 'mise (言語と CLI ツール)'
export PATH="$HOME/.local/bin:$PATH"
command -v mise >/dev/null || curl -fsSL https://mise.run | sh
mise trust "$DOT/mise/config.toml"
# GitHub API の回数制限を避けるため、gh でログイン済みならそのトークンを使う
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
  MISE_GITHUB_TOKEN=$(gh auth token)
  export MISE_GITHUB_TOKEN
fi
mise install
eval "$(mise activate bash)"
export PATH="$HOME/.local/share/mise/shims:$PATH"

step 'tmux プラグイン (tpm)'
[ -d ~/.tmux/plugins/tpm ] || git clone --depth 1 https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins

step 'zsh プラグイン (zinit)'
zsh -ic 'exit' </dev/null || true # 初回起動で zinit とプラグインが入る

step 'Neovim のプラグインと LSP'
nvim --headless '+Lazy! restore' +qa # lazy-lock.json と同じ版
nvim --headless "$DOT/nvim/init.lua" -c 'MasonToolsInstallSync' -c 'qa!'
nvim --headless -c "lua require('nvim-treesitter').install('all'):wait(1800000)" -c 'qa!'

if [ "$(basename "${SHELL:-}")" != zsh ]; then
  step 'ログインシェルを zsh に'
  chsh -s "$(command -v zsh)" || echo 'chsh に失敗。手動で: chsh -s $(command -v zsh)' >&2
fi

step '完了'
cat <<'EOF'
新しいシェルを開けば使えます。手動で必要なもの:
  - フォント: Nerd Font 入りのフォント(Cica など)を入れて端末で設定
  - Alacritty (Linux): rustup を入れてから cargo install alacritty (WSL は Windows Terminal を使う)
  - gh auth login (GitHub)
  - Docker: macOS / Windows(WSL) は Docker Desktop、Linux は Docker Engine (https://docs.docker.com/engine/install/)
  - Claude Code: curl -fsSL https://claude.ai/install.sh | bash
  - Claude Code の hook (会話の記録と通知): README.md の tmux-claude を参照
  - マシン固有の設定: ~/.config/mise/config.local.toml / ~/.config/avante.local.lua
EOF
