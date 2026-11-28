return {
	{
		"neovim/nvim-lspconfig",
		dependencies = { "saghen/blink.cmp" },
		config = function()
			vim.lsp.config("*", {
				capabilities = require("blink.cmp").get_lsp_capabilities(),
			})
			vim.lsp.enable({
				"lua_ls",
				"nixd",
				"pyright",
				"clangd",
				"rust_analyzer",
				"ts_ls",
				"bashls",
				"gopls",
			})
		end,
	},
}
