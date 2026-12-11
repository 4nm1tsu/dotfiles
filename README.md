# .dotfiles

macOS / Linux / WSL で同じ開発環境を作るための設定。

## セットアップ

```sh
git clone https://github.com/4nm1tsu/dotfiles.git ~/.dotfiles && ~/.dotfiles/bootstrap.sh
```

`bootstrap.sh` がやること(何度実行してもよい):

1. OS のパッケージ(zsh / tmux / ビルドツールなど。apt か Homebrew)
2. `install.sh` でシンボリックリンク(既存ファイルは `.bak-日時` に退避)
3. [mise](https://mise.jdx.dev) で言語と CLI ツール(`mise/config.toml`)
4. tmux(tpm)/ zsh(zinit)/ Neovim(lazy.nvim, mason, treesitter)のプラグイン

既にセットアップ済みのマシンで pull した後は `./install.sh && mise install` と
`nvim --headless '+Lazy! restore' +qa` で追従できる。

| 構成 | 場所 |
|---|---|
| zsh | `.zshrc` / `.zshenv`(プラグインは zinit、プロンプトは powerlevel10k: `.p10k.zsh`) |
| 言語・CLI のバージョン | `mise/config.toml`(プロジェクトの `.nvmrc` / `.python-version` も読む) |
| Neovim | `nvim/`(lazy.nvim、プラグインの版は `nvim/lazy-lock.json`) |
| tmux / Alacritty / git | `.tmux.conf` / `.alacritty.toml` / `.gitconfig` |

マシン固有の設定は dotfiles に入れない:

- `~/.config/mise/config.local.toml`: そのマシンだけで使うツール
- `~/.config/avante.local.lua`: avante の AI プロバイダ(`return { provider = ..., providers = { ... } }`)

## tmux-claude (bin/)

tmux のウィンドウ構成と各ペインの Claude Code セッションを保存・復元する。

- 構成が変わるたびに自動保存し、tmux サーバー起動時に自動復元（`claude --resume <id>` で再開）
- Alacritty を開くと自動で `tmux new -A -s 0` に入る（.zshrc）
- 手動: `prefix + S` 保存 / `prefix + C-r` 復元
- Claude の会話IDの記録と、返答が終わったときの通知 (`bin/notify`) には `~/.claude/settings.json` に以下の hook が必要:

```json
"hooks": {
  "SessionStart": [{ "hooks": [{ "type": "command", "command": "tmux-claude-hook" }] }],
  "SessionEnd":   [{ "hooks": [{ "type": "command", "command": "tmux-claude-hook" }] }],
  "Stop":         [{ "hooks": [{ "type": "command", "command": "notify 'Claude Code' 'Ready for your input.'" }] }]
}
```
