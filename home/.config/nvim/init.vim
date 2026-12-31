" Plugins: add a line like  Plug 'user/repo'  between begin and end,
" restart nvim and run :PlugInstall
call plug#begin(stdpath('config') . '/plugged')
Plug 'jiangmiao/auto-pairs'
Plug 'neovim/nvim-lspconfig'
call plug#end()

set number expandtab shiftwidth=4 tabstop=4
set mousescroll=ver:1,hor:2   " lines per scroll step (default 3)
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

" Use the terminal's own background instead of the colorscheme's
autocmd ColorScheme * highlight Normal guibg=NONE ctermbg=NONE
colorscheme default

" Follow theme-toggle, also while nvim is open
lua << LUA
local state = (vim.env.XDG_STATE_HOME or vim.env.HOME .. '/.local/state') .. '/theme-mode'
local function follow()
  local f = io.open(state)
  if not f then return end
  local mode = f:read('*l')
  f:close()
  if (mode == 'light' or mode == 'dark') and mode ~= vim.o.background then
    vim.o.background = mode
  end
end
follow()
theme_watch = vim.uv.new_fs_event()
theme_watch:start(state, {}, vim.schedule_wrap(follow))
LUA

" Saving ~/settings applies it (the launcher's Settings applies on closing instead)
lua << LUA
vim.api.nvim_create_autocmd('BufWritePost', {
  pattern = vim.env.HOME .. '/settings',
  callback = function()
    if vim.env.SETTINGS_EDITING then return end
    local out = vim.fn.system({ vim.env.HOME .. '/vault/scripts/settings', 'apply' })
    print(vim.trim(out))
  end,
})
LUA
