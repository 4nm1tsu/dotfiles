-- プラグインに依存しないキーマップ。LSP は lua/plugins/lsp.lua、補完は lua/plugins/completion.lua。
local map = vim.keymap.set

-- ESC2回でハイライト消す
map('n', '<Esc><Esc>', '<cmd>nohl<CR>', { silent = true })

-- tab間の移動
map('n', '<Space>t', '<cmd>tabe<CR>', { silent = true })
map('n', '<Space>j', '<cmd>tabprevious<CR>', { silent = true })
map('n', '<Space>k', '<cmd>tabnext<CR>', { silent = true })

-- バッファ移動
map('n', 'gb', '<cmd>bnext<CR>', { silent = true })
map('n', 'gB', '<cmd>bprev<CR>', { silent = true })

map('n', '<leader>uu', [[i<C-r>=trim(system('uuidgen'))<CR><Esc>]])

-- <C-j>/<C-k>: 旧 coc の「フロートがあればスクロール、なければページ送り/カーソル移動」の後者。
-- 補完ドキュメントのスクロールは blink.cmp 側で同じキーに割り当て、ここへフォールバックする。
map({ 'n', 'x' }, '<C-j>', '<C-f>')
map({ 'n', 'x' }, '<C-k>', '<C-b>')
map('i', '<C-j>', '<Right>')
map('i', '<C-k>', '<Left>')

-- 一般ユーザ権限でも sudo 保存可能に
vim.api.nvim_create_user_command('SudoWriteCurrentBuffer', function()
  local askpass = vim.fn.tempname()
  local password = vim.fn.inputsecret('Enter Password: ')
  vim.fn.writefile({ '#!/bin/sh', 'printf %s ' .. vim.fn.shellescape(password) }, askpass)
  vim.fn.setfperm(askpass, 'rwx------')
  vim.env.SUDO_ASKPASS = askpass
  local ok, err = pcall(vim.cmd, 'silent write !sudo -A tee % > /dev/null')
  vim.fn.delete(askpass)
  vim.env.SUDO_ASKPASS = nil
  if ok then
    vim.bo.modified = false
  else
    vim.notify(err, vim.log.levels.ERROR)
  end
end, {})
