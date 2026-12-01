-- ~/.config/nvim/after/plugin/treesitter.lua
-- Parsers, highlighting and folding. Block text objects / sticky context: lua/devsetup/pkgs/treesitter.lua
require("nvim-treesitter").setup({
  install_dir = vim.fn.stdpath("data") .. "/site",
})

require("nvim-treesitter").install({
  "bash",
  "c",
  "dockerfile",
  "git_rebase",
  "git_config",
  "go",
  "http",
  "html",
  "javascript",
  "json",
  "latex",
  "lua",
  "markdown",
  "markdown_inline",
  "perl",
  "python",
  "query",
  "regex",
  "rust",
  "sql",
  "terraform",
  "tsx",
  "vim",
  "vimdoc",
  "yaml",
})

-- Folding: everything starts unfolded; fold lines keep their syntax colours.
-- za toggle · zc/zo close/open · zM/zR all · zMzv "only the block I'm in" (see NVIM_GUIDE.md)
vim.opt.foldlevelstart = 99
vim.opt.foldtext = ""
vim.opt.fillchars:append({ fold = " " })

-- Start tree-sitter highlighting for any filetype with a parser, and fold by syntax
-- tree there. Buffers without a parser keep Neovim's default (manual) folding.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
        vim.wo[win][0].foldmethod = "expr"
        vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
      end
    end
  end,
})
