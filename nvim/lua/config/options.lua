local opt = vim.opt

opt.mouse = ''

-- 行番号
opt.number = true
opt.relativenumber = true
opt.cursorline = true

opt.sidescroll = 1 -- 横のスクロールを細かく
opt.scrolloff = 7 -- 数行余裕を持たせてスクロールする

opt.fileencoding = 'utf-8' -- 保存時の文字コード
opt.fileencodings = { 'ucs-bom', 'utf-8', 'euc-jp', 'cp932' } -- 読み込み時の文字コードの自動判別. 左側が優先される
opt.fileformats = { 'unix', 'dos', 'mac' } -- 改行コードの自動判別. 左側が優先される

-- 検索
opt.ignorecase = true
opt.smartcase = true -- 検索パターンに大文字を含んでいたら大文字小文字を区別する

opt.whichwrap = 'b,s,h,l,<,>,[,],~' -- カーソルの左右移動で行末から次の行の行頭への移動が可能になる
opt.showmatch = true -- 括弧の対応関係を一瞬表示する
opt.clipboard = 'unnamedplus' -- クリップボード連携(Linux は xsel/xclip、macOS は pbcopy)
opt.termguicolors = true
opt.shortmess:append('I') -- 起動時メッセージ出さない

-- ステータスライン
opt.laststatus = 3 -- ステータスラインを一つだけ表示
opt.cmdheight = 2
opt.updatetime = 100
opt.signcolumn = 'auto'
opt.pumblend = 0 -- 透過すると補完のアイコン右半分に文字が被る

-- タブ・インデント
opt.expandtab = true -- タブ入力を複数の空白入力に置き換える
opt.tabstop = 2 -- 画面上でタブ文字が占める幅(この値のみ変更)
opt.cindent = true
opt.cinoptions:append({ ':0', 'N-s' }) -- switch内のcaseのインデント幅(:h cinoptions-values)
opt.shiftwidth = 0 -- 0 の場合 tabstop に従う
opt.softtabstop = -1 -- 負の場合 shiftwidth に従う

vim.g.markdown_recommended_style = 0 -- markdown のインデント幅(デフォルト4)を無視
vim.g.python_recommended_style = 0 -- :h ft-python-plugin

vim.filetype.add({
  extension = { s = 'nasm' }, -- .s 拡張子を nasm として読み込み
  pattern = {
    -- docker-compose 用 LSP (docker_compose_language_service) のため
    ['.*compose%.ya?ml'] = 'yaml.docker-compose',
  },
})

-- 診断表示(旧 coc / ALE の記号と色を引き継ぐ)
vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { current_line = true, prefix = '>' }, -- 旧 ALE: カーソル行だけ virtual text
  float = { border = 'single' },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '\u{f659}',
      [vim.diagnostic.severity.WARN] = '\u{ea6c}',
      [vim.diagnostic.severity.INFO] = '\u{f7fc}',
      [vim.diagnostic.severity.HINT] = '\u{f835}',
    },
  },
})
