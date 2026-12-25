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

-- Markdown rendering. render-markdown links its highlights to the active colorscheme (everforest).
vim.pack.add({
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/nvim-mini/mini.icons",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
})

-- Neovim bundles markdown parsers; installing others needs the tree-sitter CLI.
if vim.fn.executable("tree-sitter") == 1 then
  pcall(function()
    require("nvim-treesitter").install({ "markdown", "markdown_inline", "html", "latex", "yaml" })
  end)
end

require("mini.icons").setup()
require("render-markdown").setup({})
