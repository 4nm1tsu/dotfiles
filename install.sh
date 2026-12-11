#!/usr/bin/env bash
# dotfiles のシンボリックリンクを張る(何度実行してもよい)。ツールのインストールまでするなら bootstrap.sh。
DOT_DIRECTORY=~/.dotfiles
cd "$DOT_DIRECTORY" || exit 1
config_home=${XDG_CONFIG_HOME:-$HOME/.config}

# 既存の実体ファイル/ディレクトリは .bak-日時 に退避してからリンクする
link() {
  local src=$1 dst=$2
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv -v "$dst" "$dst.bak-$(date +%Y%m%d%H%M%S)"
  fi
  ln -snfv "$src" "$dst"
}

# ホーム直下のドットファイル
for f in .??*; do
  case $f in .git|.gitignore) continue ;; esac
  link "$DOT_DIRECTORY/$f" "$HOME/$f"
done

# ~/.config 以下
link "$DOT_DIRECTORY/nvim" "$config_home/nvim"
link "$DOT_DIRECTORY/mise/config.toml" "$config_home/mise/config.toml"
link "$DOT_DIRECTORY/git/ignore" "$config_home/git/ignore"

# 自作スクリプト
for f in "$DOT_DIRECTORY"/bin/*; do
  link "$f" "$HOME/.local/bin/$(basename "$f")"
done

# Claude Code: ステータスラインと返答通知の hook を ~/.claude/settings.json に入れる (未設定のときだけ。ほかの設定は触らない)
python3 - <<'PY'
import json, os, shutil, time
p = os.path.expanduser('~/.claude/settings.json')
d = json.load(open(p)) if os.path.exists(p) else {}
changed = False
if 'statusLine' not in d:
    d['statusLine'] = {'type': 'command', 'command': '~/.local/bin/claude-statusline'}
    changed = True
if not d.get('hooks', {}).get('Stop'):
    d.setdefault('hooks', {})['Stop'] = [{'hooks': [{'type': 'command', 'command': "notify 'Claude Code' 'Ready for your input.'"}]}]
    changed = True
if changed:
    os.makedirs(os.path.dirname(p), exist_ok=True)
    if os.path.exists(p):
        shutil.copy(p, p + '.bak-' + time.strftime('%Y%m%d%H%M%S'))
    json.dump(d, open(p, 'w'), indent=2, ensure_ascii=False)
    print('updated', p)
PY

echo "$(tput setaf 2)Deploy dotfiles complete! ✔︎$(tput sgr0)"
