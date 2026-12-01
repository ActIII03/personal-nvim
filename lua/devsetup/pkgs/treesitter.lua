-- Tree-sitter and the block-aware extras built on it.
-- Parser install + highlighting + folding are wired in after/plugin/treesitter.lua.
return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate",
    },

    -- Text objects + motions for syntax blocks: vaf / dic / ]f / [k ... (see NVIM_GUIDE.md)
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("nvim-treesitter-textobjects").setup({
                select = { lookahead = true }, -- `vaf` jumps forward to the next function if not inside one
                move = { set_jumps = true }, -- block jumps land in the jumplist (<C-o> goes back)
            })

            local select = require("nvim-treesitter-textobjects.select")
            local move = require("nvim-treesitter-textobjects.move")
            local swap = require("nvim-treesitter-textobjects.swap")

            local objects = {
                f = { "@function", "function" },
                k = { "@call", "call (e.g. one .lpf(...) in a chain)" },
                a = { "@parameter", "argument" },
                o = { "@block", "block { }" },
                C = { "@class", "class" },
                ["/"] = { "@comment", "comment" },
            }
            for key, obj in pairs(objects) do
                local capture, name = obj[1], obj[2]
                vim.keymap.set({ "x", "o" }, "a" .. key, function()
                    select.select_textobject(capture .. ".outer", "textobjects")
                end, { desc = "around " .. name })
                if capture ~= "@comment" then
                    vim.keymap.set({ "x", "o" }, "i" .. key, function()
                        select.select_textobject(capture .. ".inner", "textobjects")
                    end, { desc = "inside " .. name })
                end
            end

            -- ]f [f  next/prev function start, ]F [F  function end; same for k (call), o (block)
            for key, obj in pairs({ f = objects.f, k = objects.k, o = objects.o }) do
                local capture, name = obj[1] .. ".outer", obj[2]
                local up = key:upper()
                local map = function(lhs, fn, desc)
                    vim.keymap.set({ "n", "x", "o" }, lhs, function()
                        fn(capture, "textobjects")
                    end, { desc = desc })
                end
                map("]" .. key, move.goto_next_start, "next " .. name .. " start")
                map("[" .. key, move.goto_previous_start, "previous " .. name .. " start")
                map("]" .. up, move.goto_next_end, "next " .. name .. " end")
                map("[" .. up, move.goto_previous_end, "previous " .. name .. " end")
            end

            -- Swap the argument under the cursor with the next / previous one
            vim.keymap.set("n", "<leader>a", function()
                swap.swap_next("@parameter.inner")
            end, { desc = "swap argument with next" })
            vim.keymap.set("n", "<leader>A", function()
                swap.swap_previous("@parameter.inner")
            end, { desc = "swap argument with previous" })
        end,
    },

    -- Sticky header: keeps the opening line(s) of the block you're in visible at the top
    {
        "nvim-treesitter/nvim-treesitter-context",
        event = { "BufReadPost", "BufNewFile" },
        opts = { max_lines = 3, multiline_threshold = 1, mode = "cursor" },
        keys = {
            {
                "<leader>tc",
                function()
                    require("treesitter-context").toggle()
                end,
                desc = "toggle sticky context header",
            },
            {
                "[x",
                function()
                    require("treesitter-context").go_to_context(vim.v.count1)
                end,
                desc = "jump to start of enclosing block",
            },
        },
    },
}
