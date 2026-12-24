vim.pack.add({ 'https://github.com/ribru17/bamboo.nvim' }, { confirm = false })
require('bamboo').setup({ style = 'multiplex', transparent = true, term_colors = true })
require('bamboo').load()
