return {
    {
        "mfussenegger/nvim-lint",
        event = {
            "BufReadPre",
            "BufNewFile",
        },
        config = function()
            local lint = require("lint")

            -- Only linters whose binary is installed; a missing one would raise an
            -- ENOENT error on every BufEnter. Install with :Mason or the system package manager.
            local wanted = {
                javascript = { "eslint_d" },
                typescript = { "eslint_d" },
                javascriptreact = { "eslint_d" },
                typescriptreact = { "eslint_d" },
                svelte = { "eslint_d" },
                kotlin = { "ktlint" },
                terraform = { "tflint" },
                ruby = { "standardrb" },
            }
            lint.linters_by_ft = {}
            for ft, names in pairs(wanted) do
                local available = vim.tbl_filter(function(name)
                    local linter = lint.linters[name]
                    if type(linter) == "function" then
                        linter = linter()
                    end
                    local cmd = type(linter) == "table" and linter.cmd or name
                    if type(cmd) == "function" then
                        cmd = cmd()
                    end
                    return vim.fn.executable(cmd) == 1
                end, names)
                if #available > 0 then
                    lint.linters_by_ft[ft] = available
                end
            end

            local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

            vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
                group = lint_augroup,
                callback = function()
                    lint.try_lint()
                end,
            })

            vim.keymap.set("n", "<leader>ll", function()
                lint.try_lint()
            end, { desc = "Trigger linting for current file" })
        end,
    },

    {
        "stevearc/conform.nvim",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            local conform = require("conform")

            conform.setup({
                stop_after_first = true,

                formatters_by_ft = {
                    lua = { "stylua" },
                    python = { "black" },
                    svelte = { "prettierd", "prettier" },
                    javascript = { "prettierd", "prettier" },
                    typescript = { "prettierd", "prettier" },
                    javascriptreact = { "prettierd", "prettier" },
                    typescriptreact = { "prettierd", "prettier" },
                    json = { "prettierd", "prettier" },
                    graphql = { "prettierd", "prettier" },
                    java = { "google-java-format" },
                    kotlin = { "ktlint" },
                    ruby = { "standardrb" },
                    markdown = { "prettierd", "prettier" },
                    erb = { "htmlbeautifier" },
                    html = { "htmlbeautifier" },
                    sh = { "shfmt" },
                    bash = { "shfmt" },
                    proto = { "buf" },
                    rust = { "rustfmt" },
                    yaml = { "prettierd", "prettier" },
                    toml = { "taplo" },
                    css = { "prettierd", "prettier" },
                    scss = { "prettierd", "prettier" },
                },
            })

            vim.api.nvim_create_autocmd("BufWritePre", {
                pattern = "*",
                callback = function(args)
                    require("conform").format({ bufnr = args.buf })
                end,
            })

            vim.keymap.set({ "n", "v" }, "<leader>l", function()
                conform.format({
                    lsp_format = "fallback",
                    async = false,
                    timeout_ms = 500,
                })
            end, { desc = "Format file or range (in visual mode)" })
        end,
    },
}
