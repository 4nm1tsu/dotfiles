-- 補完 (旧 coc.nvim の補完 + coc-snippets + coc-db + coc-emoji)
-- キー操作は旧 coc の割り当てと同じ:
--   <C-n>/<S-Tab> 候補の次/前   <C-l> 確定   <C-e> キャンセル   <C-h> シグネチャ
--   <Tab>/<S-Tab> スニペットのプレースホルダ移動   <C-j>/<C-k> ドキュメントのスクロール

-- 旧 coc-settings.json の suggest.completionItemKindLabels (Cica = Nerd Fonts v2 のコードポイント)
local kind_icons = {
  Function = '\u{f794}',
  Method = '\u{f6a6}',
  Constructor = '\u{f6a6}',
  Variable = '\u{f71b}',
  Constant = '\u{f8ff}',
  Struct = '\u{fb44}',
  Class = '\u{f0e8}',
  Interface = '\u{eb61}',
  Text = '\u{e612}',
  Enum = '\u{f435}',
  EnumMember = '\u{f02b}',
  Module = '\u{f668}',
  Color = '\u{e22b}',
  Property = '\u{fab6}',
  Field = '\u{f93d}',
  Unit = '\u{f475}',
  File = '\u{f471}',
  Value = '\u{f8a3}',
  Event = '\u{facd}',
  Folder = '\u{f115}',
  Keyword = '\u{f893}',
  Snippet = '\u{f64d}',
  Operator = '\u{f915}',
  Reference = '\u{f55a}',
  TypeParameter = '\u{ea92}',
}

return {
  {
    'L3MON4D3/LuaSnip',
    version = 'v2.*',
    lazy = true,
    dependencies = { 'rafamadriz/friendly-snippets', 'honza/vim-snippets' },
    config = function()
      require('luasnip.loaders.from_vscode').lazy_load() -- friendly-snippets
      require('luasnip.loaders.from_snipmate').lazy_load() -- honza/vim-snippets
      require('luasnip.loaders.from_snipmate').lazy_load({ paths = { vim.fn.expand('~/.dotfiles/snippets') } })
    end,
  },

  {
    -- Neovim の Lua API の型と補完(lua_ls 用)
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = { library = { { path = '${3rd}/luv/library', words = { 'vim%.uv' } } } },
  },

  {
    'saghen/blink.cmp',
    version = '1.*', -- リリース版ならビルド済みの fuzzy matcher をダウンロードする
    event = { 'InsertEnter' },
    dependencies = { 'L3MON4D3/LuaSnip', 'moyiz/blink-emoji.nvim' },
    opts = {
      keymap = {
        preset = 'none',
        ['<C-n>'] = { 'select_next', 'show' },
        ['<C-p>'] = { 'select_prev', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
        ['<Tab>'] = { 'snippet_forward', 'fallback' },
        ['<C-l>'] = { 'accept', 'fallback' },
        ['<C-e>'] = { 'cancel', 'fallback' },
        ['<C-h>'] = { 'show_signature', 'hide_signature', 'fallback' },
        ['<C-j>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-k>'] = { 'scroll_documentation_up', 'fallback' },
      },
      appearance = { kind_icons = kind_icons },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        menu = {
          draw = { columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } } },
        },
      },
      signature = { enabled = true },
      snippets = { preset = 'luasnip' },
      cmdline = { enabled = false }, -- コマンドラインは従来どおり wildmenu
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
        per_filetype = {
          sql = { 'lsp', 'dadbod', 'snippets', 'buffer' },
          mysql = { 'lsp', 'dadbod', 'snippets', 'buffer' },
          plsql = { 'lsp', 'dadbod', 'snippets', 'buffer' },
          lua = { inherit_defaults = true, 'lazydev' },
          markdown = { inherit_defaults = true, 'emoji' },
          gitcommit = { inherit_defaults = true, 'emoji' },
        },
        providers = {
          lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
          dadbod = {
            name = 'Dadbod',
            module = 'vim_dadbod_completion.blink',
            -- 接続用のクライアント(psql など)がないとエラーになり、ほかの候補まで出なくなるので無効にする
            enabled = function()
              local url = vim.b.db or vim.g.db
              if type(url) ~= 'string' then return false end
              local client = ({ postgres = 'psql', postgresql = 'psql', mysql = 'mysql', mariadb = 'mariadb', sqlite = 'sqlite3' })[url:match('^(%w+):')]
              return client == nil or vim.fn.executable(client) == 1
            end,
          },
          emoji = { name = 'Emoji', module = 'blink-emoji', score_offset = 15 },
        },
      },
    },
  },
}
