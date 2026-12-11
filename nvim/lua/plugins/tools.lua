-- DB / デバッガ / AI / その他
return {
  -- DB ------------------------------------------------------------------------
  { 'tpope/vim-dadbod', cmd = 'DB', lazy = true },
  {
    'kristijanhusak/vim-dadbod-completion',
    ft = { 'sql', 'mysql', 'plsql' },
    dependencies = { 'tpope/vim-dadbod' }, -- db#resolve を使う
  },
  {
    'kristijanhusak/vim-dadbod-ui',
    cmd = { 'DBUI', 'DBUIToggle', 'DBUIAddConnection', 'DBUIFindBuffer' },
    dependencies = { 'tpope/vim-dadbod' },
  },
  {
    -- :GripConnect で接続先選択、:Grip <table> でテーブルを編集可能な表として開く
    'joryeugene/dadbod-grip.nvim',
    cmd = { 'Grip', 'GripConnect' },
    dependencies = { 'tpope/vim-dadbod' },
    keys = { { '<Space>D', '<cmd>GripConnect<CR>', silent = true } },
    opts = {},
  },
  { 'jsborjesson/vim-uppercase-sql', ft = { 'sql', 'mysql', 'plsql' } },

  -- デバッガ ------------------------------------------------------------------
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      { 'rcarriga/nvim-dap-ui', dependencies = { 'nvim-neotest/nvim-nio' } },
      'theHamsta/nvim-dap-virtual-text',
      -- デバッガ本体は mason で入れる(旧 DAPInstall.nvim)。:DapInstall <name> か :Mason から
      { 'jay-babu/mason-nvim-dap.nvim', dependencies = { 'mason-org/mason.nvim' } },
    },
    keys = {
      { '<space>db', function() require('dap').toggle_breakpoint() end, silent = true },
      { '<space>dc', function() require('dap').continue() end, silent = true },
      { '<space>ds', function() require('dap').disconnect() end, silent = true },
      { '<space>du', function() require('dapui').toggle() end, silent = true },
      { '<C-Down>', function() require('dap').step_over() end, silent = true },
      { '<C-Up>', function() require('dap').step_out() end, silent = true },
      { '<C-Right>', function() require('dap').step_into() end, silent = true },
    },
    config = function()
      local dap = require('dap')
      dap.defaults.fallback.force_external_terminal = true
      dap.defaults.fallback.terminal_win_cmd = 'belowright new'
      dap.defaults.fallback.external_terminal = { command = 'alacritty', args = { '-e' } }

      local sign = function(name, text)
        vim.fn.sign_define(name, { text = text, texthl = name, linehl = 'NONE', numhl = 'NONE' })
      end
      sign('DapBreakpoint', '\u{f28d}')
      sign('DapStopped', '\u{f144}')
      sign('DapLogPoint', '\u{f0f6}')
      sign('DapBreakpointRejected', '\u{f28d}')

      require('dapui').setup()
      require('nvim-dap-virtual-text').setup({})
      -- mason で入れたデバッガを自動で dap に登録する
      require('mason-nvim-dap').setup({ handlers = {} })
    end,
  },

  -- AI ------------------------------------------------------------------------
  {
    'ravitemer/mcphub.nvim',
    cmd = 'MCPHub',
    lazy = true,
    dependencies = { 'nvim-lua/plenary.nvim' },
    -- mcp-hub 本体は mise で入れる (mise/config.toml の npm:mcp-hub)
    opts = { auto_approve = true },
  },
  {
    'avante-corp/avante.nvim',
    build = 'make',
    event = 'VeryLazy',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'MunifTanjim/nui.nvim',
      'nvim-tree/nvim-web-devicons',
      'MeanderingProgrammer/render-markdown.nvim',
      'ravitemer/mcphub.nvim',
      'ColinKennedy/mega.cmdparse',
      'ColinKennedy/mega.logging',
    },
    keys = {
      { '<space>u', '<Plug>(AvanteToggle)', mode = 'n', silent = true },
      { '<space>u', '<Plug>(AvanteAsk)', mode = 'x', silent = true },
    },
    opts = {
      input = { provider = 'native' }, -- dressing.nvim はアーカイブ済み
      selector = { provider = 'telescope' },
      disabled_tools = {
        'list_files', -- Built-in file operations
        'search_files',
        'read_file',
        'create_file',
        'rename_file',
        'delete_file',
        'create_dir',
        'rename_dir',
        'delete_dir',
        'bash', -- Built-in terminal access
      },
      -- system_prompt as function ensures LLM always has latest MCP server state
      system_prompt = function()
        local hub = require('mcphub').get_hub_instance()
        return hub and hub:get_active_servers_prompt() or ''
      end,
      -- Using function prevents requiring mcphub before it's loaded
      custom_tools = function() return { require('mcphub.extensions.avante').mcp_tool() } end,
      provider = 'ollama',
      providers = {
        ollama = {
          endpoint = 'http://127.0.0.1:11434/v1',
          model = 'Llama-3-ELYZA-JP-8B-q4_k_m.gguf:latest',
        },
      },
    },
    config = function(_, opts)
      -- マシン固有のプロバイダ設定(仕事用など)は dotfiles に入れず、
      -- ~/.config/avante.local.lua に `return { provider = ..., providers = { ... } }` の形で書く
      local path = vim.fn.expand('~/.config/avante.local.lua')
      if vim.uv.fs_stat(path) then
        local ok, local_opts = pcall(dofile, path)
        if ok and type(local_opts) == 'table' then
          opts = vim.tbl_deep_extend('force', opts, local_opts)
        else
          vim.notify('avante.local.lua: ' .. tostring(local_opts), vim.log.levels.WARN)
        end
      end
      require('avante').setup(opts)
    end,
  },

  -- その他 --------------------------------------------------------------------
  { 'vyfor/cord.nvim', event = 'VeryLazy', build = ':Cord update', opts = {} },
}
