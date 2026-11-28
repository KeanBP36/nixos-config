return {
	"saghen/blink.cmp",
	version = "1.*",
	dependencies = { "rafamadriz/friendly-snippets" },
	opts = {
		keymap = {
			preset = "default",
			["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
			["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
		},
		appearance = { nerd_font_variant = "mono" },
		completion = {
			documentation = { auto_show = true, auto_show_delay_ms = 200 },
			ghost_text = { enabled = true },
			menu = { border = "rounded" },
		},
		signature = { enabled = true },
		sources = { default = { "lsp", "path", "snippets", "buffer" } },
		fuzzy = { implementation = "lua" }, -- avoids Rust binary issues on NixOS
	},
}
