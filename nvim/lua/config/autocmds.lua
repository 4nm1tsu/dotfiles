local group = vim.api.nvim_create_augroup('config', {})
local autocmd = function(event, opts)
  vim.api.nvim_create_autocmd(event, vim.tbl_extend('force', { group = group }, opts))
end

-- 編集箇所のカーソルを記憶
autocmd('BufReadPost', {
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- 自動改行させない
autocmd('FileType', { command = 'setlocal textwidth=0' })

autocmd('FileType', { pattern = 'go', command = 'setlocal noexpandtab tabstop=2' })
autocmd('FileType', { pattern = 'python', command = 'setlocal tabstop=4' })

-- ヤンクした範囲を光らせる(旧 coc-yank)
autocmd('TextYankPost', {
  callback = function() vim.hl.on_yank({ timeout = 300 }) end,
})
