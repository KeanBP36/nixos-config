return {
	{
		"nvim-tree/nvim-tree.lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		opts = {
			view = { width = 30 },
			renderer = {
				group_empty = true,
				indent_markers = { enable = true },
			},
			filters = { dotfiles = false },
		},
	},
}
