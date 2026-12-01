return {
	-- UI Enhancements
	"nvim-tree/nvim-web-devicons", -- File icons

	-- Startup menu
	{
		"startup-nvim/startup.nvim",
		dependencies = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" },
		config = function()
			require("startup").setup()
		end,
	},

	-- Breadcrumbs (file > function > ...) at the top of each window, from LSP symbols
	{
		"utilyre/barbecue.nvim",
		version = "*",
		dependencies = {
			"SmiteshP/nvim-navic",
			"nvim-tree/nvim-web-devicons",
		},
		config = function()
			require("barbecue").setup()
		end,
	},
}
