return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			require("nvim-treesitter").install({
				-- Configuration and scripting
				"nix",
				"bash",
				"zsh",
				"fish",
				"vim",
				"vimdoc",
				"cmake",
				"dockerfile",
				"terraform",
				"yaml",
				"json",
				"xml",
				"toml",
				"ini",

				-- Programming languages
				"lua",
				"luadoc",
				"python",
				"rust",
				"c",
				"cpp",
				"go",
				"kotlin",
				"fennel",

				-- Web development
				"html",
				"css",
				"scss",
				"javascript",
				"typescript",
				"tsx",
				"jsdoc",
				"jsonc",

				-- Game development and shaders
				"gdscript",
				"glsl",
				"qmljs",

				-- Data and markup
				"markdown",
				"markdown_inline",
				"html",
				"regex",
				"query",
				"sql",
				"graphql",

				-- Documentation
				"rst",
				"latex",
				"comment",
			})

			vim.api.nvim_create_autocmd("FileType", {
				callback = function(args)
					pcall(vim.treesitter.start, args.buf)
				end,
			})
		end,
	},
}
