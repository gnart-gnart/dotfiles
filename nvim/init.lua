vim.g.mapleader = ' '
local o = vim.opt
o.number = true
o.relativenumber = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.ignorecase = true
o.smartcase = true
o.termguicolors = true
o.background = 'dark'

-- WSL clipboard, from `:help clipboard-wsl`
if vim.fn.has('wsl') == 1 then
  local paste = [=[powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))]=]
  vim.g.clipboard = {
    name = 'WslClipboard',
    copy = { ['+'] = 'clip.exe', ['*'] = 'clip.exe' },
    paste = { ['+'] = paste, ['*'] = paste },
    cache_enabled = 0,
  }
end
o.clipboard = 'unnamedplus'

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function() vim.hl.on_yank() end,
})

require('plugins.bamboo')
