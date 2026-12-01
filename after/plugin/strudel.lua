-- ~/.config/nvim/after/plugin/strudel.lua
-- Strudel / rustel scores (*.strudel, incl. aminLib3r's state/prebake.strudel).
--
-- Own filetype "strudel" (not "javascript") on purpose: conform would run
-- prettier on save, which rewrites 'single' quotes to "double". In Strudel
-- that changes meaning ("..." = mini-notation Pattern, '...' = plain string),
-- and eslint_d would flag every Strudel global as undefined.

vim.filetype.add({ extension = { strudel = "strudel" } })

-- Highlighting: reuse the JavaScript tree-sitter parser (already installed).
vim.treesitter.language.register("javascript", "strudel")

-- Completion, hover (K), signature help and lint diagnostics from rustel.
local rustel = vim.fn.executable("rustel-dev") == 1 and "rustel-dev" or "rustel"
if vim.fn.executable(rustel) == 1 then
  vim.lsp.config("rustel", {
    cmd = { rustel, "lsp", "--stdio", "--no-update-check" },
    filetypes = { "strudel" },
    root_markers = { "rustel-set.json", ".git" },
  })
  vim.lsp.enable("rustel")
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "strudel",
  callback = function(args)
    local bo = vim.bo[args.buf]
    bo.commentstring = "// %s"
    bo.shiftwidth = 2
    bo.tabstop = 2
    bo.expandtab = true
  end,
})
