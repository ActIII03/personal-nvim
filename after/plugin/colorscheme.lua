-- Colorscheme: calvera, with a transparent background.
vim.g.calvera_italic_comments = true
vim.g.calvera_italic_keywords = false
vim.g.calvera_italic_functions = true
vim.g.calvera_italic_variables = false
vim.g.calvera_contrast = true
vim.g.calvera_borders = false
vim.g.calvera_disable_background = true

vim.cmd("hi Normal guibg=NONE ctermbg=NONE")
vim.cmd("hi NonText guibg=NONE ctermbg=NONE")

require("calvera").set()
