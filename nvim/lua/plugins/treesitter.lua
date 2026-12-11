return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false, -- main ブランチは遅延読み込み非対応
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').setup({})
      local group = vim.api.nvim_create_augroup('config_treesitter', {})

      -- 起動時に全パーサーをチェックして不足分だけインストール
      vim.api.nvim_create_autocmd('VimEnter', {
        group = group,
        once = true,
        callback = function() pcall(vim.cmd, 'TSInstall all') end,
      })

      -- FileType ごとに Tree-sitter を有効化
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        callback = function()
          if pcall(vim.treesitter.start) then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  {
    -- 関数/クラスのテキストオブジェクト if/af/ic/ac (旧 coc-funcobj / coc-classobj)
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
      require('nvim-treesitter-textobjects').setup({ select = { lookahead = true } })
      local select = function(query)
        return function() require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects') end
      end
      for lhs, query in pairs({
        ['if'] = '@function.inner',
        ['af'] = '@function.outer',
        ['ic'] = '@class.inner',
        ['ac'] = '@class.outer',
      }) do
        vim.keymap.set({ 'x', 'o' }, lhs, select(query))
      end
    end,
  },

  { 'nvim-treesitter/nvim-treesitter-context', event = { 'BufReadPost', 'BufNewFile' }, opts = {} },
}
