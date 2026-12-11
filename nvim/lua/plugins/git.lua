return {
  {
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
      signs = {
        add = { text = '│' },
        change = { text = '│' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
        untracked = { text = '┆' },
      },
      signs_staged_enable = false,
      numhl = true,
      current_line_blame = true, -- Toggle with `:Gitsigns toggle_current_line_blame`
      current_line_blame_opts = { virt_text = false, delay = 150 },
      current_line_blame_formatter = '<author>, <author_time:%R> - <summary>',
      preview_config = { border = 'single' },
      on_attach = function(bufnr)
        local gs = require('gitsigns')
        local function map(mode, l, r) vim.keymap.set(mode, l, r, { buffer = bufnr }) end

        -- Navigation
        map('n', ']c', function()
          if vim.wo.diff then vim.cmd.normal({ ']c', bang = true }) else gs.nav_hunk('next') end
        end)
        map('n', '[c', function()
          if vim.wo.diff then vim.cmd.normal({ '[c', bang = true }) else gs.nav_hunk('prev') end
        end)

        -- Actions
        map('n', '<space>ga', gs.stage_hunk)
        map('n', '<space>gr', gs.reset_hunk)
        map('v', '<space>ga', function() gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end)
        map('v', '<space>gr', function() gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end)
        map('n', '<space>gA', gs.stage_buffer)
        map('n', '<space>gu', gs.undo_stage_hunk)
        map('n', '<space>gR', gs.reset_buffer)
        map('n', '<space>gp', gs.preview_hunk)
        map('n', '<space>gB', function() gs.blame_line({ full = true }) end)
        map('n', '<space>gD', gs.toggle_deleted)

        -- Text object
        map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>')
      end,
    },
  },

  {
    'tpope/vim-fugitive',
    cmd = { 'Git', 'G', 'Gvdiff', 'Gdiffsplit', 'Gread', 'Gwrite' },
    keys = {
      { '<Space>gc', '<cmd>Git commit<CR>' },
      { '<Space>gb', '<cmd>Git blame<CR>' },
      { '<Space>gd', '<cmd>Gvdiff<CR>' },
    },
  },

  {
    -- VSCode 風の差分 (旧 diffview)。ファイルの変更を見張るので AI が書き換えた分もそのまま出る
    -- :CodeDiff (今の変更) / :CodeDiff main / :CodeDiff history / :CodeDiff pr <番号>
    'esmuellert/codediff.nvim',
    cmd = 'CodeDiff',
    keys = {
      {
        '<Space>h',
        function()
          -- `%` はファイルを開いていないとリビジョン名と解釈されてエラーになるので、自分で展開する
          local f = vim.api.nvim_buf_get_name(0)
          if vim.bo.buftype == '' and vim.fn.filereadable(f) == 1 then
            vim.cmd('CodeDiff history ' .. vim.fn.fnameescape(f))
          else
            vim.cmd('CodeDiff history')
          end
        end,
        desc = 'git の履歴 (ファイルを開いていればそのファイルの)',
      },
    },
  },
}
