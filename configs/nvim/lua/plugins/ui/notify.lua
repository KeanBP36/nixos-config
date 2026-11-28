return {

	"rcarriga/nvim-notify",
	config = function()
		local notify = require("notify")
		notify.setup({
			render = "wrapped-compact",
			stages = "fade",
			timeout = 2500,
			max_width = 60,
			fps = 60,
			background_colour = "#110d11",
		})
		vim.notify = notify
	end,
}
