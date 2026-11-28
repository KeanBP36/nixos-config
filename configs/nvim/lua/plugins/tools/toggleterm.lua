return {
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		opts = {
			open_mapping = [[<C-\>]],
			direction = "float",
			start_in_insert = true,
			persist_mode = false,
			close_on_exit = true,
			shade_terminals = false,
			float_opts = {
				border = "rounded",
				width = function()
					return math.floor(vim.o.columns * 0.6)
				end,
				height = function()
					return math.floor(vim.o.lines * 0.4)
				end,
			},
		},
	},
}
