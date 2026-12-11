-- 編集・ナビゲーション
local top = { layout_config = { prompt_position = 'top' } }

return {
  {
    'nvim-telescope/telescope.nvim',
    cmd = 'Telescope',
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-tree/nvim-web-devicons' },
    keys = {
      {
        '<C-f>',
        function()
          require('telescope.builtin').find_files(vim.tbl_extend('force', top, {
            hidden = true,
            find_command = { 'rg', '--files', '--hidden', '-g', '!.git' },
          }))
        end,
        silent = true,
      },
      { '<Space>l', function() require('telescope.builtin').live_grep(top) end, silent = true },
      { '<leader>fb', '<cmd>Telescope buffers<CR>' },
      { '<leader>fh', '<cmd>Telescope help_tags<CR>' },
    },
    config = function()
      local actions = require('telescope.actions')
      require('telescope').setup({
        defaults = {
          mappings = {
            i = {
              -- esc一回で抜ける
              ['<esc>'] = { actions.close, type = 'action', opts = { nowait = true, silent = true } },
            },
          },
          sorting_strategy = 'ascending',
          layout_strategy = 'flex',
          layout_config = {
            flex = { flip_columns = 161 }, -- half 27" monitor, scientifically calculated
            horizontal = { preview_cutoff = 0, preview_width = { padding = 27 } },
            vertical = { preview_cutoff = 0, preview_height = { padding = 7 } },
          },
        },
      })
    end,
  },

  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = 'v3.x',
    cmd = 'Neotree',
    dependencies = { 'nvim-lua/plenary.nvim', 'MunifTanjim/nui.nvim', 'nvim-tree/nvim-web-devicons' },
    keys = { { '<C-n>', '<cmd>Neotree toggle reveal_force_cwd<CR>', silent = true } },
    opts = {
      event_handlers = {
        {
          -- ファイルを開いたら自動で閉じる
          event = 'file_open_requested',
          handler = function() require('neo-tree.command').execute({ action = 'close' }) end,
        },
      },
      filesystem = {
        bind_to_cwd = true, -- vim の cwd と neo-tree のルートを連動
        cwd_target = { sidebar = 'tab', current = 'window' },
      },
      window = { mappings = { ['<esc>'] = 'close_window' } },
    },
  },

  {
    'hedyhli/outline.nvim',
    cmd = { 'Outline', 'OutlineOpen' },
    keys = { { '<Space>v', '<cmd>belowright Outline!<CR>', silent = true } },
    opts = {},
  },

  { 'windwp/nvim-autopairs', event = 'InsertEnter', opts = {} },
  { 'windwp/nvim-ts-autotag', event = { 'BufReadPre', 'BufNewFile' }, opts = {} },

  {
    'axelvc/template-string.nvim',
    ft = { 'typescript', 'javascript', 'typescriptreact', 'javascriptreact', 'python' },
    opts = {
      filetypes = { 'typescript', 'javascript', 'typescriptreact', 'javascriptreact', 'python' },
      jsx_brackets = true,
      remove_template_string = false,
      restore_quotes = { normal = [[']], jsx = [["]] },
    },
  },

  {
    -- ドキュメントコメント生成(旧 coc-pydocstring もこれで)
    'danymat/neogen',
    cmd = 'Neogen',
    keys = { { '<Space>G', function() require('neogen').generate() end, silent = true } },
    opts = { enabled = true, input_after_comment = true, snippet_engine = 'luasnip' },
  },

  { 'mattn/emmet-vim', ft = { 'html', 'css', 'scss', 'javascriptreact', 'typescriptreact', 'vue', 'php' } },

  {
    'dhruvasagar/vim-table-mode',
    event = 'InsertEnter',
    cmd = { 'TableModeToggle', 'TableModeEnable' },
    config = function()
      -- 行頭で || と打つと table mode に入り、__ で抜ける
      vim.cmd([[
        function! s:isAtStartOfLine(mapping)
          let text_before_cursor = getline('.')[0 : col('.')-1]
          let mapping_pattern = '\V' . escape(a:mapping, '\')
          let comment_pattern = '\V' . escape(substitute(&l:commentstring, '%s.*$', '', ''), '\')
          return (text_before_cursor =~? '^' . ('\v(' . comment_pattern . '\v)?') . '\s*\v' . mapping_pattern . '\v$')
        endfunction
        inoreabbrev <expr> <bar><bar>
              \ <SID>isAtStartOfLine('\|\|') ?
              \ '<c-o>:TableModeEnable<cr><bar><space><bar><left><left>' : '<bar><bar>'
        inoreabbrev <expr> __
              \ <SID>isAtStartOfLine('__') ?
              \ '<c-o>:silent! TableModeDisable<cr>' : '__'
      ]])
    end,
  },

  {
    'embear/vim-localvimrc',
    lazy = false,
    init = function()
      vim.g.localvimrc_ask = 0
      vim.g.localvimrc_sandbox = 0
    end,
  },

  {
    -- :RemoteSSHFSConnect user@host:/home/user -p 22
    -- リモートに ripgrep と fd/fdfind を入れておくとよい
    'nosduco/remote-sshfs.nvim',
    cmd = { 'RemoteSSHFSConnect', 'RemoteSSHFSDisconnect', 'RemoteSSHFSEdit', 'RemoteSSHFSFindFiles', 'RemoteSSHFSLiveGrep' },
    dependencies = { 'nvim-telescope/telescope.nvim', 'nvim-lua/plenary.nvim' },
    config = function()
      require('remote-sshfs').setup({
        connections = {
          ssh_configs = { vim.fn.expand('$HOME') .. '/.ssh/config', '/etc/ssh/ssh_config' },
          sshfs_args = { '-o reconnect', '-o ConnectTimeout=5' },
        },
        mounts = { base_dir = vim.fn.expand('$HOME') .. '/.sshfs/', unmount_on_exit = true },
        handlers = {
          on_connect = { change_dir = true },
          on_disconnect = { clean_mount_folders = false },
        },
        ui = { confirm = { connect = true, change_dir = false } },
        log = { enable = false },
      })
      require('telescope').load_extension('remote-sshfs')
    end,
  },

  {
    'iamcco/markdown-preview.nvim',
    ft = 'markdown',
    cmd = { 'MarkdownPreview', 'MarkdownPreviewToggle' },
    build = function() vim.fn['mkdp#util#install']() end,
    init = function()
      vim.g.mkdp_open_to_the_world = 1 -- preview server available to others in your network
      vim.g.mkdp_echo_preview_url = 1
      vim.g.mkdp_page_title = '「${name}」'
    end,
    keys = { { '<Space>m', '<Plug>MarkdownPreview', ft = 'markdown', silent = true } },
  },

  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown', 'Avante' },
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    opts = { file_types = { 'markdown', 'Avante' } },
  },

  { 'd2lang/d2-vim', ft = 'd2' },
  { 'ravsii/tree-sitter-d2', ft = 'd2', build = 'make nvim-install' },
}
