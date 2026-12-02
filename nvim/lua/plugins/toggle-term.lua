return {
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		opts = {
			size = 15,

			hide_numbers = false,

			shade_filetypes = {},
			shade_terminals = true,
			shading_factor = 2,

			start_in_insert = true,
			insert_mappings = true,
			terminal_mappings = true,

			persist_size = true,
			persist_mode = true,

			close_on_exit = false,

			float_opts = {
				border = "rounded",
				winblend = 0,
			},
		},
		config = function(_, opts)
			require("toggleterm").setup(opts)

			-- Always open the floating terminal in terminal (insert) mode instead of
			-- restoring the mode it was last left in (which is what persist_mode does).
			local Terminal = require("toggleterm.terminal")
			local restore_mode = Terminal.Terminal.__restore_mode
			Terminal.Terminal.__restore_mode = function(self)
				if self.direction == "float" then
					self:set_mode(Terminal.mode.INSERT)
				else
					restore_mode(self)
				end
			end
		end,
	},
}
