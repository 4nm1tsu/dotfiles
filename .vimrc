"----------------------------------------------------------
" 基本設定
"----------------------------------------------------------
" このファイル内の autocmd はすべて vimrc グループに入れる(再読込時の重複防止)
augroup vimrc
  autocmd!
augroup END

"マウス無効化
set mouse=

"行番号
set number
set relativenumber
set cursorline

"横のスクロールを細かく
set sidescroll=1
"数行余裕を持たせてスクロールする
set scrolloff=7

set fileencoding=utf-8 " 保存時の文字コード
set fileencodings=ucs-boms,utf-8,euc-jp,cp932 " 読み込み時の文字コードの自動判別. 左側が優先される
set fileformats=unix,dos,mac " 改行コードの自動判別. 左側が優先される

"検索
set incsearch
set ignorecase
set smartcase " 検索パターンに大文字を含んでいたら大文字小文字を区別する
set hlsearch
" ESC2回でハイライト消す
nnoremap <silent> <Esc><Esc> :nohl<CR>

set whichwrap=b,s,h,l,<,>,[,],~ " カーソルの左右移動で行末から次の行の行頭への移動が可能になる
set showmatch " 括弧の対応関係を一瞬表示する
set wildmenu "コマンドモードのタブ補完
set backspace=indent,eol,start
set clipboard=unnamedplus "クリップボードをつかえるようにする(要xclip)
set termguicolors
set shortmess+=I "起動時メッセージ出さない

"ステータスライン
set laststatus=3 " ステータスラインを一つだけ表示
set showmode
set showcmd
set ruler

"tab間の移動
nnoremap <silent><Space>t :tabe<CR>
nnoremap <silent><Space>j :tabprevious<CR>
nnoremap <silent><Space>k :tabnext<CR>

"バッファ移動
nnoremap <silent>gb :bnext<CR>
nnoremap <silent>gB :bprev<CR>

nnoremap <leader>uu i<c-r>=trim(system('uuidgen'))<cr><esc>

" 編集箇所のカーソルを記憶
autocmd vimrc BufReadPost *
      \ if line("'\"") > 0 && line("'\"") <= line("$") |
      \   exe "normal! g'\"" |
      \ endif

"自動改行させない
autocmd vimrc FileType * setlocal textwidth=0

"----------------------------------------------------------
" タブ・インデント
"----------------------------------------------------------
set expandtab " タブ入力を複数の空白入力に置き換える
set tabstop=2 " 画面上でタブ文字が占める幅(この値のみ変更)
set cindent
set cinoptions+=:0,N-s "switch内のcaseのインデント幅(:h cinoptions-values)
set shiftwidth=0 " smartindentで増減する幅(0の場合tabstopに従う)
set softtabstop=-1 " 連続した空白に対してタブキーやバックスペースキーでカーソルが動く幅(負の場合shiftwidthに従う)

autocmd vimrc FileType go setlocal noexpandtab tabstop=2
autocmd vimrc FileType python setlocal tabstop=4

"markdownのインデント幅(デフォルト4)を無視
let g:markdown_recommended_style = 0
"pythonのデフォルト設定無視 :h ft-python-plugin
let g:python_recommended_style = 0

".s拡張子をnasmとして読み込み
autocmd vimrc BufNewFile,BufRead *.s set filetype=nasm

" for docker-compose lang server(needs "npm i -g @microsoft/compose-language-service")
autocmd vimrc FileType yaml if bufname("%") =~# "compose.yml" | set ft=yaml.docker-compose | endif

"一般ユーザ権限でもsudo保存可能に
function! s:sudo_write_current_buffer() abort
  let l:askpass = tempname()
  let $SUDO_ASKPASS = l:askpass
  try
    call writefile(['#!/bin/sh', 'printf %s ' . shellescape(inputsecret('Enter Password: '))], l:askpass)
    call setfperm(l:askpass, 'rwx------')
    write ! sudo -A tee % > /dev/null
  finally
    call delete(l:askpass)
  endtry
endfunction
command! SudoWriteCurrentBuffer call s:sudo_write_current_buffer()

"----------------------------------------------------------
" プラグイン
"----------------------------------------------------------
"ale(プラグイン読み込み前に設定する必要あり)
let g:ale_disable_lsp = 1
let g:ale_sign_highlight_linenrs = 1

if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
        \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  autocmd vimrc VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin('~/.vim/plugged')

" 共通ライブラリ
Plug 'nvim-lua/plenary.nvim' " for telescope, gitsigns, avante.nvim, mcphub
Plug 'MunifTanjim/nui.nvim' " for neo-tree, avante.nvim
Plug 'stevearc/dressing.nvim' " for avante.nvim
Plug 'ryanoasis/vim-devicons'
Plug 'kyazdani42/nvim-web-devicons' " for telescope, bufferline, incline

" 見た目
Plug 'sainnhe/everforest'
Plug 'nvim-lualine/lualine.nvim'
Plug 'akinsho/bufferline.nvim'
Plug 'b0o/incline.nvim'
Plug 'SmiteshP/nvim-navic' " for incline.nvim
Plug 'neovim/nvim-lspconfig' " for nvim-navic
Plug 'shellRaining/hlchunk.nvim'
Plug 'petertriho/nvim-scrollbar', {'branch': 'v1'} " main は 2026-11 に v2 へ移行(設定非互換)
Plug 'kevinhwang91/nvim-hlslens'
Plug 'rcarriga/nvim-notify'
Plug 'unblevable/quick-scope'
Plug 'folke/todo-comments.nvim'
Plug 'MTDL9/vim-log-highlighting'

" 編集・ナビゲーション
Plug 'nvim-telescope/telescope.nvim'
Plug 'fannheyward/telescope-coc.nvim'
Plug 'nvim-neo-tree/neo-tree.nvim'
Plug 'hedyhli/outline.nvim'
Plug 'windwp/nvim-autopairs'
Plug 'windwp/nvim-ts-autotag'
Plug 'axelvc/template-string.nvim'
Plug 'danymat/neogen'
Plug 'mattn/emmet-vim'
Plug 'dhruvasagar/vim-table-mode'
Plug 'embear/vim-localvimrc'
Plug 'nosduco/remote-sshfs.nvim'

" 言語サポート
Plug 'neoclide/coc.nvim', {'branch': 'release'}
Plug 'w0rp/ale'
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate', 'branch': 'main'}
Plug 'nvim-treesitter/nvim-treesitter-context'
Plug 'honza/vim-snippets'
Plug 'rafamadriz/friendly-snippets'
Plug 'ravsii/tree-sitter-d2', { 'do': 'make nvim-install' }
Plug 'terrastruct/d2-vim'
Plug 'iamcco/markdown-preview.nvim', { 'do': { -> mkdp#util#install() }, 'for': ['markdown', 'vim-plug']}
Plug 'MeanderingProgrammer/render-markdown.nvim' " for avante.nvim

" git
Plug 'lewis6991/gitsigns.nvim'
Plug 'tpope/vim-fugitive'
Plug 'sindrets/diffview.nvim'

" DB
Plug 'tpope/vim-dadbod'
Plug 'kristijanhusak/vim-dadbod-ui'
Plug 'kristijanhusak/vim-dadbod-completion'
Plug 'joryeugene/dadbod-grip.nvim'
Plug 'jsborjesson/vim-uppercase-sql'

" デバッガ
Plug 'mfussenegger/nvim-dap'
Plug 'rcarriga/nvim-dap-ui', {'commit': '6b6081ad244ae5aa1358775cc3c08502b04368f9'}
Plug 'Pocco81/DAPInstall.nvim', {'commit': '24923c3', 'branch': 'dev'}
Plug 'nvim-telescope/telescope-dap.nvim'
Plug 'theHamsta/nvim-dap-virtual-text'

" AI
Plug 'ColinKennedy/mega.logging' " for mega.cmdparse
Plug 'ColinKennedy/mega.cmdparse' " for avante.nvim
Plug 'yetone/avante.nvim', {'branch': 'main', 'do': 'make'}
Plug 'ravitemer/mcphub.nvim', { 'do': 'npm install -g mcp-hub@latest && nodenv rehash' }

" その他
Plug 'vyfor/cord.nvim'

call plug#end()

"----------------------------------------------------------
" カラースキーム
"----------------------------------------------------------
colorscheme everforest
hi! link DiagnosticError ALEErrorSign
hi! link DiagnosticWarn ALEWarningSign
hi! link DiagnosticInfo ALEInfoSign
hi! link DiagnosticHint Label

syntax on

"透過すると補完のアイコン右半分にに文字が被る
set pumblend=0

"----------------------------------------------------------
" lualine
"----------------------------------------------------------
lua <<EOF
require('lualine').setup {
  options = {
    icons_enabled = true,
    theme = 'auto',
    component_separators = { left = '', right = '' },
    section_separators = { left = '', right = '' },
    disabled_filetypes = {},
    always_divide_middle = true,
    globalstatus = true,
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch', 'diff', { 'diagnostics', sources = { 'nvim_diagnostic', 'coc', 'ale' } } },
    lualine_c = { 'filename' },
    lualine_x = { 'encoding', 'fileformat', 'filetype' },
    lualine_y = { 'progress' },
    lualine_z = { 'location' },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = { 'filename' },
    lualine_x = { 'location' },
    lualine_y = {},
    lualine_z = {},
  },
  extensions = {},
}
EOF

"----------------------------------------------------------
" ale
"----------------------------------------------------------
let g:ale_linters_explicit = 1
let g:ale_linters = {}
let g:ale_fixers = {}

" virtualtextにエラー表示
let g:ale_virtualtext_cursor = 1
let g:ale_fix_on_save = 0
let g:ale_virtualtext_prefix = '>'
let g:ale_sign_error = ''
let g:ale_sign_warning = ''
let g:ale_sign_info = ''
let g:ale_sign_style_error = ''
let g:ale_sign_style_warning = ''
"エラー間の移動
nmap <silent> [a <Plug>(ale_previous_wrap)
nmap <silent> ]a <Plug>(ale_next_wrap)
nnoremap <silent> <Space>F :ALEFix<CR>

"----------------------------------------------------------
" coc
"----------------------------------------------------------
let g:coc_global_extensions = ['coc-db', 'coc-json', 'coc-texlab', 'coc-sql', 'coc-sh', 'coc-pyright', 'coc-pydocstring', 'coc-phpls', 'coc-html', 'coc-htmlhint', 'coc-css', 'coc-cssmodules', 'coc-go', 'coc-clangd', 'coc-emoji', 'coc-vimlsp', 'coc-spell-checker', 'coc-yaml', 'coc-yank', 'coc-markdownlint', 'coc-snippets', 'coc-highlight', 'coc-tsserver', 'coc-vetur', 'coc-lightbulb', 'coc-java', 'coc-haxe', 'coc-lua', 'coc-eslint', 'coc-toml', 'coc-diagnostic', 'coc-prettier', 'coc-docker']

let g:coc_filetype_map = {
      \ 'yaml.docker-compose': 'dockercompose',
      \ }

" TextEdit might fail if hidden is not set.
set hidden
" Some servers have issues with backup files, see #649.
set nobackup
set nowritebackup
" Give more space for displaying messages.
set cmdheight=2
set updatetime=100
" Don't pass messages to |ins-completion-menu|.
set shortmess+=c
set signcolumn=auto

" C-nで補完を開く/次の候補
inoremap <silent><expr> <C-n>
      \ coc#pum#visible() ? coc#pum#next(1):
      \ CheckBackspace() ? "\<C-n>" :
      \ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"

function! CheckBackspace() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" C-lで確定(enter一発で改行したい)←tabだと副作用が大きい
inoremap <silent><expr> <C-l> coc#pum#visible() ? coc#pum#confirm()
      \: "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"
" キャンセルはデフォルトでC-e

"signature表示
inoremap <silent> <C-h> <C-r>=CocActionAsync('showSignatureHelp')<CR>

" 診断間の移動
nmap <silent> [e <Plug>(coc-diagnostic-prev)
nmap <silent> ]e <Plug>(coc-diagnostic-next)

" GoTo code navigation.
nmap <silent> ]d <Plug>(coc-definition)
nnoremap <silent> ]t :<C-u>Telescope coc type_definitions layout_config={"prompt_position":"top"}<CR>
nnoremap <silent> ]i :<C-u>Telescope coc implementations layout_config={"prompt_position":"top"}<CR>
nnoremap <silent> ]r :<C-u>Telescope coc references layout_config={"prompt_position":"top"}<CR>
nnoremap <silent> <C-h> :call CocActionAsync('doHover')<CR>

" Use K to show documentation in preview window.
nnoremap <silent> K :call <SID>show_documentation()<CR>

function! s:show_documentation()
  if (index(['vim','help'], &filetype) >= 0)
    execute 'h '.expand('<cword>')
  elseif (coc#rpc#ready())
    call CocActionAsync('doHover')
  else
    execute '!' . &keywordprg . " " . expand('<cword>')
  endif
endfunction

" Highlight the symbol and its references when holding the cursor.
autocmd vimrc CursorHold * silent call CocActionAsync('highlight')

" Symbol renaming.
nmap <Space>n <Plug>(coc-rename)

" Formatting
nmap <Space>f <Plug>(coc-format)
xmap <Space>f <Plug>(coc-format-selected)
nnoremap <Space>i :call CocActionAsync('runCommand', 'editor.action.organizeImport')<CR>
autocmd vimrc FileType markdown nnoremap <buffer><silent> <Space>f :call CocAction('runCommand', 'markdownlint.fixAll')<CR>

autocmd vimrc FileType typescript,json setl formatexpr=CocAction('formatSelected')
" Update signature help on jump placeholder.
autocmd vimrc User CocJumpPlaceholder call CocActionAsync('showSignatureHelp')

" Code actions
xmap <silent> <Space>a <Plug>(coc-codeaction-selected)
nmap <silent> <Space>a <Plug>(coc-codeaction-cursor)
nmap <silent> <Space>A <Plug>(coc-codeaction-source)
xmap <silent> <Space>r <Plug>(coc-codeaction-refactor-selected)
nmap <silent> <Space>r <Plug>(coc-codeaction-refactor)
nmap <silent> <Space>L <Plug>(coc-codelens-action)
" Apply AutoFix to problem on the current line.
nmap <Space>qf <Plug>(coc-fix-current)

" Map function and class text objects
" NOTE: Requires 'textDocument.documentSymbol' support from the language server.
xmap if <Plug>(coc-funcobj-i)
omap if <Plug>(coc-funcobj-i)
xmap af <Plug>(coc-funcobj-a)
omap af <Plug>(coc-funcobj-a)
xmap ic <Plug>(coc-classobj-i)
omap ic <Plug>(coc-classobj-i)
xmap ac <Plug>(coc-classobj-a)
omap ac <Plug>(coc-classobj-a)

" Remap <C-j> and <C-k> for scroll float windows/popups.
nnoremap <silent><nowait><expr> <C-j> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-f>"
nnoremap <silent><nowait><expr> <C-k> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-b>"
inoremap <silent><nowait><expr> <C-j> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(1)\<cr>" : "\<Right>"
inoremap <silent><nowait><expr> <C-k> coc#float#has_scroll() ? "\<c-r>=coc#float#scroll(0)\<cr>" : "\<Left>"
vnoremap <silent><nowait><expr> <C-j> coc#float#has_scroll() ? coc#float#scroll(1) : "\<C-f>"
vnoremap <silent><nowait><expr> <C-k> coc#float#has_scroll() ? coc#float#scroll(0) : "\<C-b>"

"telescope-coc
nnoremap <silent><nowait> <space>s :<C-u>Telescope coc document_symbols layout_config={"prompt_position":"top"}<CR>
nnoremap <silent><nowait> <space>e :<C-u>Telescope coc diagnostics layout_config={"prompt_position":"top"}<CR>

"coc-highlight
nnoremap <silent><Space>p :call CocAction('pickColor')<CR>

"coc-snippets
" Use <C-x> for convert visual selected code to snippet
xmap <C-x> <Plug>(coc-convert-snippet)
let g:coc_snippet_next = '<tab>'
let g:coc_snippet_prev = '<S-tab>'

"----------------------------------------------------------
" neo-tree
"----------------------------------------------------------
nnoremap <silent><c-n> :Neotree toggle reveal_force_cwd<CR>
lua <<EOF
require('neo-tree').setup({
  event_handlers = {
    {
      -- ファイルを開いたら自動で閉じる
      event = 'file_open_requested',
      handler = function()
        require('neo-tree.command').execute({ action = 'close' })
      end,
    },
  },
  filesystem = {
    bind_to_cwd = true, -- true creates a 2-way binding between vim's cwd and neo-tree's root
    cwd_target = {
      sidebar = 'tab', -- sidebar is when position = left or right
      current = 'window', -- current is when position = current
    },
  },
  window = {
    mappings = {
      ['<esc>'] = 'close_window',
    },
  },
})
EOF

"----------------------------------------------------------
" git
"----------------------------------------------------------
lua <<EOF
require('gitsigns').setup {
  signs = {
    add          = { text = '│' },
    change       = { text = '│' },
    delete       = { text = '_' },
    topdelete    = { text = '‾' },
    changedelete = { text = '~' },
    untracked    = { text = '┆' },
  },
  signs_staged_enable = false,
  numhl = true,
  current_line_blame = true, -- Toggle with `:Gitsigns toggle_current_line_blame`
  current_line_blame_opts = {
    virt_text = false,
    delay = 150,
  },
  current_line_blame_formatter = '<author>, <author_time:%R> - <summary>',
  preview_config = {
    border = 'single',
  },
  on_attach = function(bufnr)
    local gs = require('gitsigns')

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    -- Navigation
    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal({ ']c', bang = true })
      else
        gs.nav_hunk('next')
      end
    end)
    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal({ '[c', bang = true })
      else
        gs.nav_hunk('prev')
      end
    end)

    -- Actions
    map('n', '<space>ga', gs.stage_hunk)
    map('n', '<space>gr', gs.reset_hunk)
    map('v', '<space>ga', function() gs.stage_hunk { vim.fn.line('.'), vim.fn.line('v') } end)
    map('v', '<space>gr', function() gs.reset_hunk { vim.fn.line('.'), vim.fn.line('v') } end)
    map('n', '<space>gA', gs.stage_buffer)
    map('n', '<space>gu', gs.undo_stage_hunk)
    map('n', '<space>gR', gs.reset_buffer)
    map('n', '<space>gp', gs.preview_hunk)
    map('n', '<space>gB', function() gs.blame_line { full = true } end)
    map('n', '<space>gD', gs.toggle_deleted)

    -- Text object
    map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>')
  end,
}
EOF

"fugitive
nnoremap <Space>gc :Git commit<CR>
nnoremap <Space>gb :Git blame<CR>
nnoremap <Space>gd :Gvdiff<CR>

"diffview (:tabclose to close)
nnoremap <silent><space>h :DiffviewFileHistory %<CR>

"----------------------------------------------------------
" telescope
"----------------------------------------------------------
nnoremap <silent> <C-f> <cmd>Telescope find_files hidden=true layout_config={"prompt_position":"top"} find_command={'rg','--files','--hidden','-g','!.git'}<cr>
nnoremap <silent> <Space>l <cmd>Telescope live_grep layout_config={"prompt_position":"top"}<cr>
nnoremap <leader>fb <cmd>Telescope buffers<cr>
nnoremap <leader>fh <cmd>Telescope help_tags<cr>
lua <<EOF
local actions = require('telescope.actions')

require('telescope').setup({
  defaults = {
    mappings = {
      i = {
        -- esc一回で抜ける
        ['<esc>'] = {
          actions.close,
          type = 'action',
          opts = { nowait = true, silent = true },
        },
      },
    },
    sorting_strategy = 'ascending',
    layout_strategy = 'flex',
    layout_config = {
      flex = {
        flip_columns = 161, -- half 27" monitor, scientifically calculated
      },
      horizontal = {
        preview_cutoff = 0,
        preview_width = { padding = 27 },
      },
      vertical = {
        preview_cutoff = 0,
        preview_height = { padding = 7 },
      },
    },
  },
  extensions = {
    coc = {
      theme = 'ivy',
      prefer_locations = true, -- always use Telescope locations to preview definitions/declarations/implementations etc
    },
  },
})
require('telescope').load_extension('coc')
require('telescope').load_extension('dap')
require('telescope').load_extension('remote-sshfs')
EOF

"----------------------------------------------------------
" DB
"----------------------------------------------------------
" :GripConnect で接続先選択、:Grip <table> でテーブルを編集可能な表として開く
nnoremap <silent> <Space>D :GripConnect<CR>
lua <<EOF
require('dadbod-grip').setup({})
EOF

"----------------------------------------------------------
" 編集補助
"----------------------------------------------------------
"outline
lua require('outline').setup({})
nnoremap <silent> <Space>v :belowright Outline!<CR>

"nvim-autopairs
lua require('nvim-autopairs').setup({})

"nvim-ts-autotag
lua require('nvim-ts-autotag').setup()

"template-string
lua <<EOF
require('template-string').setup({
  filetypes = { 'typescript', 'javascript', 'typescriptreact', 'javascriptreact', 'python' },
  jsx_brackets = true, -- must add brackets to jsx attributes
  remove_template_string = false, -- remove backticks when there are no template string
  restore_quotes = {
    -- quotes used when "remove_template_string" option is enabled
    normal = [[']],
    jsx = [["]],
  },
})
EOF

"neogen
lua require('neogen').setup({ enabled = true, input_after_comment = true })
nnoremap <silent> <space>G :lua require('neogen').generate()<CR>

"vim-table-mode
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

"localvimrc
let g:localvimrc_ask = 0
let g:localvimrc_sandbox = 0

" quick-scope
let g:qs_highlight_on_keys = ['f', 'F']
highlight QuickScopePrimary guifg='#afff5f' gui=underline ctermfg=155 cterm=underline
highlight QuickScopeSecondary guifg='#5fffff' gui=underline ctermfg=81 cterm=underline

"markdown-preview.nvim
let g:mkdp_open_to_the_world = 1 " preview server available to others in your network
let g:mkdp_echo_preview_url = 1
let g:mkdp_page_title = '「${name}」'
nmap <silent><Space>m <Plug>MarkdownPreview

"render-markdown
lua require('render-markdown').setup({ file_types = { 'markdown', 'Avante' }, enable = true })

"----------------------------------------------------------
" 見た目系プラグイン
"----------------------------------------------------------
"hlchunk
lua <<EOF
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
  line_num = {
    enable = false,
  },
  blank = {
    enable = false,
  },
})
EOF

"nvim-scrollbar (デフォルトとの差分のみ)
lua <<EOF
require('scrollbar').setup({
  handle = {
    highlight = 'Pmenu',
  },
  marks = {
    Search = { highlight = 'Title' },
  },
  excluded_filetypes = {
    'blink-cmp-menu',
    'dropbar_menu',
    'dropbar_menu_fzf',
    'DressingInput',
    'cmp_docs',
    'cmp_menu',
    'noice',
    'prompt',
    'TelescopePrompt',
    'neo-tree',
    'neo-tree-popup',
  },
  handlers = {
    gitsigns = true,
    search = true, -- Requires hlslens
  },
})
EOF

"nvim-treesitter-context
lua require('treesitter-context').setup({})

"todo-comments
lua require('todo-comments').setup({})

"incline
lua <<EOF
local helpers = require('incline.helpers')
local navic = require('nvim-navic')
local devicons = require('nvim-web-devicons')
require('incline').setup {
  window = {
    padding = 0,
    margin = { horizontal = 0, vertical = 0 },
  },
  render = function(props)
    local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ':t')
    if filename == '' then
      filename = '[No Name]'
    end
    local ft_icon, ft_color = devicons.get_icon_color(filename)
    local modified = vim.bo[props.buf].modified
    local res = {
      ft_icon and { ' ', ft_icon, ' ', guibg = ft_color, guifg = helpers.contrast_color(ft_color) } or '',
      ' ',
      { filename, gui = modified and 'bold,italic' or 'bold' },
    }
    -- NOTE: navic は LSP に attach されていないため現状は表示されない(coc 利用のため)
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
}
EOF

"bufferline
lua require('bufferline').setup({ options = { diagnostics = 'coc' } })
" :bnext と違い bufferline 上の並び順で移動する
nnoremap <silent>]b :BufferLineCycleNext<CR>
nnoremap <silent>[b :BufferLineCyclePrev<CR>

"----------------------------------------------------------
" デバッガ
"----------------------------------------------------------
lua <<EOF
local dap = require('dap')
dap.defaults.fallback.force_external_terminal = true
dap.defaults.fallback.terminal_win_cmd = 'belowright new'
dap.defaults.fallback.external_terminal = {
  command = 'alacritty',
  args = { '-e' },
}
vim.fn.sign_define('DapBreakpoint', { text = '', texthl = 'DapBreakpoint', linehl = 'NONE', numhl = 'NONE' })
vim.fn.sign_define('DapStopped', { text = '', texthl = 'DapStopped', linehl = 'NONE', numhl = 'NONE' })
vim.fn.sign_define('DapLogPoint', { text = '', texthl = 'DapLogPoint', linehl = 'NONE', numhl = 'NONE' })
vim.fn.sign_define('DapBreakpointRejected', { text = '', texthl = 'DapBreakpointRejected', linehl = 'NONE', numhl = 'NONE' })

require('dapui').setup()
require('nvim-dap-virtual-text').setup()

local dap_install = require('dap-install')
dap_install.setup({
  installation_path = vim.fn.stdpath('data') .. '/dapinstall/',
  verbosely_call_debuggers = true,
})
for _, debugger in ipairs(require('dap-install.api.debuggers').get_installed_debuggers()) do
  dap_install.config(debugger)
end
EOF
nnoremap <silent><space>db <cmd>lua require'dap'.toggle_breakpoint()<CR>
nnoremap <silent><space>dc <cmd>lua require'dap'.continue()<CR>
nnoremap <silent><space>ds <cmd>lua require'dap'.disconnect()<CR>
nnoremap <silent><space>du <cmd>lua require'dapui'.toggle()<CR>
nnoremap <silent><C-Down> <cmd>lua require'dap'.step_over()<CR>
nnoremap <silent><C-Up> <cmd>lua require'dap'.step_out()<CR>
nnoremap <silent><C-Right> <cmd>lua require'dap'.step_into()<CR>

"----------------------------------------------------------
" AI
"----------------------------------------------------------
lua <<EOF
require('mcphub').setup({
  auto_approve = true,
})

require('avante_lib').load()
require('avante').setup({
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
  custom_tools = function()
    return {
      require('mcphub.extensions.avante').mcp_tool(),
    }
  end,

  provider = 'openai',
  providers = {
    openai = {
      model = 'REMOVED',
    },
    ollama = {
      endpoint = 'http://127.0.0.1:11434/v1',
      model = 'Llama-3-ELYZA-JP-8B-q4_k_m.gguf:latest',
    },
  },
})
EOF
nmap <silent> <space>u <Plug>(AvanteToggle)
vmap <silent> <space>u <Plug>(AvanteAsk)

"----------------------------------------------------------
" remote-sshfs.nvim
"----------------------------------------------------------
" NOTE: :RemoteSSHFSConnect user@host:/home/user -p 22
" NOTE: To install `ripgrep` and `fd/fdfind` is recommended on remote server.
lua <<EOF
require('remote-sshfs').setup {
  connections = {
    ssh_configs = {
      vim.fn.expand('$HOME') .. '/.ssh/config',
      '/etc/ssh/ssh_config',
    },
    sshfs_args = {
      '-o reconnect',
      '-o ConnectTimeout=5',
    },
  },
  mounts = {
    base_dir = vim.fn.expand('$HOME') .. '/.sshfs/',
    unmount_on_exit = true,
  },
  handlers = {
    on_connect = { change_dir = true },
    on_disconnect = { clean_mount_folders = false },
  },
  ui = {
    confirm = {
      connect = true,
      change_dir = false,
    },
  },
  log = { enable = false },
}
EOF

"----------------------------------------------------------
" treesitter
"----------------------------------------------------------
lua <<EOF
require('nvim-treesitter').setup({})

local group = vim.api.nvim_create_augroup('treesitter_all', {})

-- 起動時に全パーサーをチェックして不足分だけインストール
vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  once = true,
  callback = function()
    pcall(vim.cmd, 'TSInstall all')
  end,
})

-- FileType ごとに Tree-sitter を有効化
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  callback = function()
    pcall(vim.treesitter.start)
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
EOF

"----------------------------------------------------------
" ハイライト上書き(最後に置く)
"----------------------------------------------------------
highlight StatusLine term=None cterm=None gui=None " lualine
highlight StatusLineNC term=None cterm=None gui=None " lualine
highlight TabLineFill term=None cterm=None gui=None " bufferline
