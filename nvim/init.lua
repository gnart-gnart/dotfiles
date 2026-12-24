vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local o = vim.opt
o.number = true
o.relativenumber = true
o.mouse = 'a'
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.termguicolors = true
o.signcolumn = 'yes'
o.scrolloff = 8
o.splitright = true
o.splitbelow = true
o.undofile = true
o.clipboard = 'unnamedplus'

if vim.env.WSL_DISTRO_NAME then
  local paste = 'powershell.exe -NoLogo -NoProfile -c '
    .. '[Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))'
  vim.g.clipboard = {
    name = 'WslClipboard',
    copy = { ['+'] = 'clip.exe', ['*'] = 'clip.exe' },
    paste = { ['+'] = paste, ['*'] = paste },
    cache_enabled = 0,
  }
elseif vim.uv.fs_stat('/usr/bin/nsl-open') or vim.uv.fs_stat('/mnt/lima-cidata') then
  -- WezTerm does not answer OSC 52 reads; use Ctrl+Shift+V for host text
  local osc52 = require('vim.ui.clipboard.osc52')
  local last = { { '' }, 'v' }
  local function copy(register)
    local send = osc52.copy(register)
    return function(lines, regtype)
      last = { lines, regtype }
      send(lines)
    end
  end
  local function paste() return last end
  vim.g.clipboard = {
    name = 'OSC 52 copy',
    copy = { ['+'] = copy('+'), ['*'] = copy('*') },
    paste = { ['+'] = paste, ['*'] = paste },
  }
end

local map = vim.keymap.set
map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('n', '<leader>w', '<cmd>write<CR>', { desc = 'Save' })
map('n', '<leader>q', '<cmd>quit<CR>', { desc = 'Quit' })
map('n', '<leader>e', '<cmd>Explore<CR>', { desc = 'File explorer' })
map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')

vim.pack.add({ 'https://github.com/ribru17/bamboo.nvim' }, { confirm = false })
require('bamboo').setup({ style = 'multiplex' })
require('bamboo').load()

vim.pack.add({ "https://github.com/xiyaowong/transparent.nvim" })
