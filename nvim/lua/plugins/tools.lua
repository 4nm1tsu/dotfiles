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
}
