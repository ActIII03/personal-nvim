-- Telescope: fuzzy finding. The fzf-native sorter is built by lazy (`make`).
local telescope = require("telescope")
pcall(telescope.load_extension, "fzf")

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "grep project" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "open buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "help tags" })
vim.keymap.set("n", "<leader>fs", builtin.lsp_document_symbols, { desc = "symbols in this file" })
vim.keymap.set("n", "<leader>fk", builtin.keymaps, { desc = "search keymaps" })
