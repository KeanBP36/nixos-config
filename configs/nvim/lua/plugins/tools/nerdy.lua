return {
	"2kabhishek/nerdy.nvim",

	cmd = "Nerdy",

	dependencies = {
		{
			"folke/snacks.nvim",
			opts = {
				picker = { enabled = true },
			},
		},
	},

	keys = {
		{ "<leader>i", "<cmd>Nerdy list<CR>", desc = "Browse Nerd Font icons" },
		{ "<leader>I", "<cmd>Nerdy recents<CR>", desc = "Recent icons" },
	},

	opts = {
		max_recents = 30,
		copy_to_clipboard = false,
		add_default_keybindings = false,
	},
}
