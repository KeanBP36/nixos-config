return {
	"2kabhishek/nerdy.nvim",
	dependencies = { "folke/snacks.nvim" },
	cmd = "Nerdy",
	opts = {
		max_recents = 30,
		copy_to_clipboard = false, -- insert the icon into your file
		add_default_keybindings = false, -- use the keys below
	},
	keys = {
		{ "<leader>i", "<cmd>Nerdy list<CR>", desc = "Browse Nerd Font icons" },
		{ "<leader>I", "<cmd>Nerdy recents<CR>", desc = "Recent icons" },
	},
}
