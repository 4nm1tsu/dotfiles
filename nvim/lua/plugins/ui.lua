-- 見た目
return {
  {
    'sainnhe/everforest',
    lazy = false,
    priority = 1000,
    config = function()
      -- colorscheme を読み直しても消えないように ColorScheme で当てる
      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('config_highlight', {}),
        pattern = 'everforest',
        callback = function()
          local hl = function(name, val) vim.api.nvim_set_hl(0, name, val) end
          -- 診断の色は旧 ALE のサインと同じにする
          hl('DiagnosticError', { link = 'ALEErrorSign' })
          hl('DiagnosticWarn', { link = 'ALEWarningSign' })
          hl('DiagnosticInfo', { link = 'ALEInfoSign' })
          hl('DiagnosticHint', { link = 'Label' })
          hl('QuickScopePrimary', { fg = '#afff5f', underline = true, ctermfg = 155, cterm = { underline = true } })
          hl('QuickScopeSecondary', { fg = '#5fffff', underline = true, ctermfg = 81, cterm = { underline = true } })
          -- lualine / bufferline の背景に色を残さない
          hl('StatusLine', {})
          hl('StatusLineNC', {})
          hl('TabLineFill', {})
        end,
      })
      vim.cmd.colorscheme('everforest')
    end,
  },

  { 'nvim-tree/nvim-web-devicons', lazy = true },

  {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    opts = {
      options = {
        theme = 'auto',
        component_separators = { left = '\u{e0b1}', right = '\u{e0b3}' },
        section_separators = { left = '\u{e0b0}', right = '\u{e0b2}' },
        globalstatus = true,
      },
      sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff', { 'diagnostics', sources = { 'nvim_diagnostic' } } },
        lualine_c = { 'filename' },
        lualine_x = { 'encoding', 'fileformat', 'filetype' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
      },
    },
  },

  {
    'akinsho/bufferline.nvim',
    event = 'VeryLazy',
    opts = { options = { diagnostics = 'nvim_lsp' } },
    keys = {
      -- :bnext と違い bufferline 上の並び順で移動する
      { ']b', '<cmd>BufferLineCycleNext<CR>', silent = true },
      { '[b', '<cmd>BufferLineCyclePrev<CR>', silent = true },
    },
  },

  {
    'b0o/incline.nvim',
    event = 'VeryLazy',
    dependencies = { 'SmiteshP/nvim-navic', 'nvim-tree/nvim-web-devicons' },
    config = function()
      local helpers = require('incline.helpers')
      local navic = require('nvim-navic')
      local devicons = require('nvim-web-devicons')
      require('incline').setup({
        window = { padding = 0, margin = { horizontal = 0, vertical = 0 } },
        render = function(props)
          local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ':t')
          if filename == '' then filename = '[No Name]' end
          local ft_icon, ft_color = devicons.get_icon_color(filename)
          local modified = vim.bo[props.buf].modified
          local res = {
            ft_icon and { ' ', ft_icon, ' ', guibg = ft_color, guifg = helpers.contrast_color(ft_color) } or '',
            ' ',
            { filename, gui = modified and 'bold,italic' or 'bold' },
          }
          -- パンくず(navic は lua/plugins/lsp.lua の LspAttach で attach する)
          if props.focused then
            for _, item in ipairs(navic.get_data(props.buf) or {}) do
              table.insert(res, {
                { ' > ', group = 'NavicSeparator' },
                { item.icon, group = 'NavicIcons' .. item.type },
                { item.name, group = 'NavicText' },
              })
            end
          end
          table.insert(res, ' ')
          return res
        end,
      })
    end,
  },

  {
    'SmiteshP/nvim-navic',
    lazy = true,
    opts = { highlight = true, lsp = { auto_attach = false } },
  },

  {
    'shellRaining/hlchunk.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
      require('hlchunk').setup({
        chunk = {
          enable = true,
          priority = 15,
          use_treesitter = true,
          chars = {
            horizontal_line = '─',
            vertical_line = '│',
            left_top = '╭',
            left_bottom = '╰',
            right_arrow = '>',
          },
          textobject = '',
          max_file_size = 1024 * 1024,
          error_sign = false,
          duration = 200,
          delay = 300,
        },
        indent = {
          enable = true,
          priority = 10,
          style = { vim.api.nvim_get_hl(0, { name = 'Whitespace' }) },
          use_treesitter = false,
          chars = { '│' },
          ahead_lines = 5,
          delay = 100,
        },
        line_num = { enable = false },
        blank = { enable = false },
      })
    end,
  },

  {
    -- main は 2026-11 に v2 へ移行(設定非互換)
    'petertriho/nvim-scrollbar',
    branch = 'v1',
    event = 'VeryLazy',
    dependencies = { 'kevinhwang91/nvim-hlslens', 'lewis6991/gitsigns.nvim' },
    opts = {
      handle = { highlight = 'Pmenu' },
      marks = { Search = { highlight = 'Title' } },
      excluded_filetypes = {
        'blink-cmp-menu', 'blink-cmp-documentation', 'blink-cmp-signature',
        'prompt', 'TelescopePrompt', 'neo-tree', 'neo-tree-popup',
      },
      handlers = {
        gitsigns = true,
        search = true, -- Requires hlslens
      },
    },
  },

  {
    'unblevable/quick-scope',
    event = 'VeryLazy',
    init = function() vim.g.qs_highlight_on_keys = { 'f', 'F' } end,
  },

  {
    'folke/todo-comments.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = {
      keywords = {
        FIX = { icon = '\u{f188} ', color = 'error', alt = { 'FIXME', 'BUG', 'FIXIT', 'ISSUE' } },
        TODO = { icon = '\u{f00c} ', color = 'info' },
        HACK = { icon = '\u{f490} ', color = 'warning' },
        WARN = { icon = '\u{f071} ', color = 'warning', alt = { 'WARNING', 'XXX' } },
        PERF = { icon = '\u{f651} ', alt = { 'OPTIM', 'PERFORMANCE', 'OPTIMIZE' } },
        NOTE = { icon = '\u{f867} ', color = 'hint', alt = { 'INFO' } },
      },
    },
  },

  { 'MTDL9/vim-log-highlighting', ft = 'log' },

  {
    -- カラーコードの色表示とピッカー(旧 coc-highlight)
    'uga-rosa/ccc.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    opts = { highlighter = { auto_enable = true, lsp = true } },
    keys = { { '<Space>p', '<cmd>CccPick<CR>', silent = true } },
  },
}
