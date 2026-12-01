return {
	"nvim-orgmode/orgmode",
	event = "VeryLazy",
	config = function()
		local dir = vim.fn.expand("~/orgfiles")
		vim.fn.mkdir(dir, "p")

		require("orgmode").setup({
			org_agenda_files = dir .. "/**/*.org",
			org_default_notes_file = dir .. "/refile.org",

			org_todo_keywords = { "TODO", "NEXT", "WAITING", "|", "DONE", "CANCELLED" },
			org_log_done = "time",
			org_hide_leading_stars = true,

			org_capture_templates = {
				t = { description = "Task", template = "* TODO %?\n  %u" },
				n = {
					description = "Note",
					template = "* %?\n  %u",
					target = dir .. "/notes.org",
				},
			},

			mappings = {
				global = {
					org_agenda = "<leader>oa",
					org_capture = "<leader>oc",
				},
			},
		})

		-- Open the main notes file
		vim.keymap.set("n", "<leader>nn", function()
			vim.cmd.edit(dir .. "/refile.org")
		end, { desc = "Open org notes" })
	end,
}
