" Plugins: add a line like  Plug 'user/repo'  between begin and end,
" restart nvim and run :PlugInstall
call plug#begin(stdpath('config') . '/plugged')
Plug 'jiangmiao/auto-pairs'
Plug 'neovim/nvim-lspconfig'
call plug#end()

set number expandtab shiftwidth=4 tabstop=4
set mousescroll=ver:2,hor:2   " lines per scroll step (default 3)
set autocomplete complete=o,. completeopt=menuone,noselect,popup

" Python: ty (completion, types) and ruff (mistakes, formatting on save)
lua << LUA
vim.lsp.enable({ 'ty', 'ruff' })
vim.diagnostic.config({ virtual_text = true })
vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = '*.py',
  callback = function() vim.lsp.buf.format({ name = 'ruff' }) end,
})
LUA
