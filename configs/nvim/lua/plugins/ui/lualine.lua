return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		local bg, fg, gray = "#110d11", "#4c444c", "#161217"
		local function mode_hl(color)
			return { a = { fg = bg, bg = color, gui = "bold" } }
		end
		require("lualine").setup({
			options = {
				globalstatus = true,
				component_separators = "",
				section_separators = "",
				theme = {
					normal = vim.tbl_extend("force", mode_hl("#ea42b4"), {
						b = { fg = fg, bg = "#110d11" },
						c = { fg = fg, bg = bg },
					}),
					insert = mode_hl("#bb4d1e"),
					visual = mode_hl("#ed5ebf"),
					replace = mode_hl("#eb5065"),
					inactive = {
						a = { fg = gray, bg = bg },
						b = { fg = gray, bg = bg },
						c = { fg = gray, bg = bg },
					},
				},
			},
		})
	end,
}
