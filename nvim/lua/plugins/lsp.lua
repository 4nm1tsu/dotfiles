-- LSP / フォーマッタ / リンタ (旧 coc.nvim + coc 拡張 + ALE)
-- サーバーやツールは mason が自動でインストールする。
--   その場で試す: :LspInstall (今のファイルタイプ向けの候補から選ぶ) か :Mason で i。入れた LSP はすぐ有効になる。
--   常に入れる:   下の servers / tools に足す(別のマシンでも自動で入る)。

-- LSP サーバー (nvim-lspconfig の名前)。インストールと有効化は mason-lspconfig が行う。
local servers = {
  'bashls', -- coc-sh
  'clangd', -- coc-clangd
  'cssls', -- coc-css
  'cssmodules_ls', -- coc-cssmodules
  'docker_compose_language_service', -- languageserver.dockercompose
  'dockerls', -- coc-docker
  'eslint', -- coc-eslint
  'gopls', -- coc-go
  'html', -- coc-html
  'intelephense', -- coc-phpls
  'jsonls', -- coc-json
  'lua_ls', -- coc-lua
  'pyright', -- coc-pyright
  'ruff', -- python の lint / format / import 整理 (旧 flake8 + black + isort。ruff format は black 互換)
  'taplo', -- coc-toml
  'texlab', -- coc-texlab
  'vtsls', -- coc-tsserver (Vue の <script> もこちらが担当)
  'vue_ls', -- coc-vetur (Vue 3。template / style を担当)
  'yamlls', -- coc-yaml
}

-- フォーマッタ / リンタ (mason のパッケージ名)
local tools = {
  'prettier', -- coc-prettier
  'stylelint', -- coc-diagnostic (css/scss)
  'markdownlint', -- coc-markdownlint
  'htmlhint', -- coc-htmlhint
  'cspell', -- coc-spell-checker
  'stylua',
  'sql-formatter', -- coc-sql
}

-- サーバーごとの設定(nvim-lspconfig の既定値に上書きマージされる)
local server_settings = {
  clangd = {
    init_options = { InlayHints = { Enabled = false } }, -- 旧 clangd.inlayHints.enable = false
  },
  jsonls = function()
    return { settings = { json = { schemas = require('schemastore').json.schemas(), validate = { enable = true } } } }
  end,
  yamlls = function()
    return {
      settings = {
        yaml = { schemaStore = { enable = false, url = '' }, schemas = require('schemastore').yaml.schemas() },
      },
    }
  end,
  lua_ls = {
    settings = { Lua = { workspace = { checkThirdParty = false }, telemetry = { enable = false } } },
  },
  vtsls = (function()
    -- 旧 coc-settings.json の inlay hints 設定
    local inlay = {
      parameterNames = { enabled = 'none', suppressWhenArgumentMatchesName = true },
      enumMemberValues = { enabled = true },
      variableTypes = { enabled = true, suppressWhenTypeMatchesName = true },
      parameterTypes = { enabled = true },
      propertyDeclarationTypes = { enabled = true },
      functionLikeReturnTypes = { enabled = true },
    }
    -- .vue の TypeScript は vtsls が @vue/typescript-plugin 経由で扱う(vue_ls v3 以降の構成)
    local vue_plugin = {
      name = '@vue/typescript-plugin',
      location = vim.fn.stdpath('data') .. '/mason/packages/vue-language-server/node_modules/@vue/language-server',
      languages = { 'vue' },
      configNamespace = 'typescript',
    }
    return {
      filetypes = { 'typescript', 'javascript', 'javascriptreact', 'typescriptreact', 'vue' },
      settings = {
        typescript = { inlayHints = inlay },
        javascript = { inlayHints = inlay },
        vtsls = { tsserver = { globalPlugins = { vue_plugin } } },
      },
    }
  end)(),
}

-- 旧 coc のキーマップを LSP の同等機能に割り当てる
local function on_attach(args)
  local buf = args.buf
  local client = vim.lsp.get_client_by_id(args.data.client_id)
  if not client then return end
  local map = function(mode, lhs, rhs) vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true }) end
  local telescope = function(picker)
    return function() require('telescope.builtin')[picker]({ layout_config = { prompt_position = 'top' } }) end
  end
  local code_action = function(kind)
    return function() vim.lsp.buf.code_action({ context = { only = { kind } } }) end
  end

  -- 診断間の移動
  map('n', '[e', function() vim.diagnostic.jump({ count = -1, float = true }) end)
  map('n', ']e', function() vim.diagnostic.jump({ count = 1, float = true }) end)

  -- 定義などへの移動
  map('n', ']d', vim.lsp.buf.definition)
  map('n', ']t', telescope('lsp_type_definitions'))
  map('n', ']i', telescope('lsp_implementations'))
  map('n', ']r', telescope('lsp_references'))
  map('n', '<C-h>', vim.lsp.buf.hover) -- K も Neovim 標準で hover
  map('n', '<Space>s', telescope('lsp_document_symbols'))
  map('n', '<Space>e', telescope('diagnostics'))

  map('n', '<Space>n', vim.lsp.buf.rename)
  map('n', '<Space>i', function()
    vim.lsp.buf.code_action({ context = { only = { 'source.organizeImports' } }, apply = true })
  end)

  -- コードアクション
  map({ 'n', 'x' }, '<Space>a', vim.lsp.buf.code_action)
  map('n', '<Space>A', code_action('source'))
  map({ 'n', 'x' }, '<Space>r', code_action('refactor'))
  map('n', '<Space>L', vim.lsp.codelens.run)
  map('n', '<Space>qf', function()
    vim.lsp.buf.code_action({
      context = { only = { 'quickfix' } },
      filter = function(action) return action.isPreferred ~= false end,
      apply = true,
    })
  end)

  -- カーソル下のシンボルと参照をハイライト(旧 CocActionAsync('highlight'))
  if client:supports_method('textDocument/documentHighlight') then
    local group = vim.api.nvim_create_augroup('lsp_highlight_' .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      group = group, buffer = buf, callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'BufLeave' }, {
      group = group, buffer = buf, callback = vim.lsp.buf.clear_references,
    })
  end

  if client:supports_method('textDocument/inlayHint') then
    vim.lsp.inlay_hint.enable(true, { bufnr = buf })
  end

  if client:supports_method('textDocument/codeLens') then
    vim.lsp.codelens.enable(true, { bufnr = buf })
  end

  if client:supports_method('textDocument/documentSymbol') then
    require('nvim-navic').attach(client, buf)
  end
end

return {
  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      'b0o/SchemaStore.nvim',
      'saghen/blink.cmp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('config_lsp', {}),
        callback = on_attach,
      })

      vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
      for name, settings in pairs(server_settings) do
        vim.lsp.config(name, type(settings) == 'function' and settings() or settings)
      end

      -- インストールは mason-tool-installer にまとめる(:MasonToolsInstallSync で同期インストールもできる)。
      -- mason-lspconfig は入っているサーバーを vim.lsp.enable する(automatic_enable は既定で有効)。
      require('mason-lspconfig').setup({ automatic_enable = { exclude = { 'stylua' } } }) -- stylua は conform で使う
      require('mason-tool-installer').setup({ ensure_installed = vim.list_extend(vim.deepcopy(servers), tools) })
    end,
  },

  {
    -- コードアクションがある行にサインを出す(旧 coc-lightbulb)
    'kosayoda/nvim-lightbulb',
    event = 'LspAttach',
    opts = { autocmd = { enabled = true } },
  },

  {
    -- フォーマット (旧 <Space>f = coc-format)
    'stevearc/conform.nvim',
    cmd = 'ConformInfo',
    keys = {
      { '<Space>f', function() require('conform').format({ async = true }) end, mode = { 'n', 'x' } },
    },
    opts = {
      default_format_opts = { lsp_format = 'fallback' },
      formatters_by_ft = {
        python = { 'ruff_organize_imports', 'ruff_format' },
        javascript = { 'prettier' },
        javascriptreact = { 'prettier' },
        typescript = { 'prettier' },
        typescriptreact = { 'prettier' },
        vue = { 'prettier' },
        sql = { 'sql_formatter' },
        json = { 'prettier' },
        html = { 'prettier' },
        css = { 'stylelint' },
        scss = { 'stylelint' },
        markdown = { 'markdownlint' }, -- 旧 markdownlint.fixAll
        lua = { 'stylua' },
      },
    },
  },

  {
    -- LSP 以外のリンタ (旧 coc-markdownlint / coc-htmlhint / coc-diagnostic / coc-spell-checker)
    'mfussenegger/nvim-lint',
    event = { 'BufReadPost', 'BufNewFile', 'BufWritePost' },
    config = function()
      local lint = require('lint')
      -- スペルミスは控えめに(旧 coc-spell-checker と同じくヒント扱い)
      lint.linters.cspell = require('lint.util').wrap(lint.linters.cspell, function(d)
        d.severity = vim.diagnostic.severity.HINT
        return d
      end)
      lint.linters_by_ft = {
        markdown = { 'markdownlint' },
        html = { 'htmlhint' },
        css = { 'stylelint' },
        scss = { 'stylelint' },
      }
      vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
        group = vim.api.nvim_create_augroup('config_lint', {}),
        callback = function()
          if vim.bo.buftype ~= '' then return end
          lint.try_lint()
          -- スペルチェックは全ファイルタイプで(cspell が入っていれば)
          if vim.fn.executable('cspell') == 1 then lint.try_lint('cspell') end
        end,
      })
    end,
  },
}
