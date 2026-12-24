-- Requires Neovim 0.12+ (built-in plugin manager: vim.pack)
vim.g.mapleader = " "
vim.opt.number = true
vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.guifont = "Maple Mono NF:h14" -- GUI clients; terminals use their own font

vim.pack.add({ "https://github.com/sainnhe/everforest" })

vim.g.everforest_background = "medium"
vim.g.everforest_transparent_background = 2
vim.g.everforest_better_performance = 1
vim.cmd.colorscheme("everforest")

for _, g in ipairs({ "Normal", "NormalNC", "NormalFloat", "SignColumn", "EndOfBuffer" }) do
  vim.api.nvim_set_hl(0, g, { bg = "NONE" })
end
