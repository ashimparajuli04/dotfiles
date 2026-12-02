return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "modern",
			-- Hide which-key's built-in help entries (z, g, <C-w>, motions,
			-- operators, text objects, marks, registers) so the popup only
			-- shows real mappings.
			plugins = {
				presets = false,
				marks = false,
				registers = false,
				spelling = false,
			},
		},
		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer local keymaps (which-key)",
			},
		},
	},
}
