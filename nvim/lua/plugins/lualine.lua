return {
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		opts = function()
			return {
				options = {
					theme = "auto",
				},

				sections = {
					lualine_a = { "mode" },

					-- noice swallows showcmd/showmode and search counts, so surface
					-- them here (components come from noice's own status API).
					lualine_x = {
						{
							require("noice").api.status.command.get,
							cond = require("noice").api.status.command.has,
						},
						{
							require("noice").api.status.mode.get,
							cond = require("noice").api.status.mode.has,
						},
						{
							require("noice").api.status.search.get,
							cond = require("noice").api.status.search.has,
						},
						"diagnostics",
					},
				},

				extensions = { "neo-tree", "toggleterm", "trouble", "quickfix" },
			}
		end,
	},
}
