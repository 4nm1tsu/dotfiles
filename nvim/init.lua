-- Neovim 設定の入口。~/.config/nvim -> ~/.dotfiles/nvim
-- Nerd Font のアイコンはすべて "\u{xxxx}" で書く(グリフを直接書くと編集ツールで消えることがある)。
-- フォントは Cica(Nerd Fonts v2 系)なので、v2 のコードポイントを使う。
require('config.options')
require('config.keymaps')
require('config.autocmds')
require('config.lazy')
