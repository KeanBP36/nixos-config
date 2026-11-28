vim.api.nvim_create_autocmd("TermOpen", {
	group = vim.api.nvim_create_augroup("TerminalSettings", { clear = true }),
	callback = function()
		vim.opt_local.number = false
		vim.opt_local.signcolumn = "no"
	end,
})

-- Popups for things Neovim only prints to the command line.
-- Only multi-line changes (more than 'report', default 2) are announced.

-- Yanks, deletes and changes
local skip_line_delta = false
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("RegisterNotify", { clear = true }),
	callback = function()
		local event = vim.v.event
		local verbs = { y = "yanked", d = "deleted", c = "changed" }
		local verb = verbs[event.operator]
		local count = #event.regcontents
		if verb and count > vim.o.report then
			-- text is locked inside this event, so show the popup right after it
			vim.schedule(function()
				vim.notify(count .. " lines " .. verb)
			end)
		end
		-- the delete is already announced, so don't announce its line change again
		if event.operator == "d" then
			skip_line_delta = true
		end
	end,
})

-- Undo and redo: wrappers that label the change and report hitting either end of history
local pending_action

local function history_move(key, label, at_end)
	return function()
		if not vim.bo.modifiable then
			return
		end
		local tick = vim.b.changedtick
		pending_action = label
		vim.cmd("silent! normal! " .. vim.v.count1 .. vim.keycode(key))
		if vim.b.changedtick == tick then
			pending_action = nil
			vim.notify(at_end, vim.log.levels.WARN)
		end
	end
end

-- Line count changes from undo, redo, paste and similar
local line_counts = {}

local function remember_line_count(args)
	if vim.bo[args.buf].buftype == "" then
		line_counts[args.buf] = vim.api.nvim_buf_line_count(args.buf)
	end
end

vim.api.nvim_create_autocmd({ "BufEnter", "BufReadPost", "InsertEnter", "InsertLeave", "BufWritePost" }, {
	group = vim.api.nvim_create_augroup("LineCountBaseline", { clear = true }),
	callback = function(args)
		skip_line_delta = false
		remember_line_count(args)
	end,
})

vim.api.nvim_create_autocmd("TextChanged", {
	group = vim.api.nvim_create_augroup("LineCountNotify", { clear = true }),
	callback = function(args)
		if vim.bo[args.buf].buftype ~= "" then
			return
		end
		local now = vim.api.nvim_buf_line_count(args.buf)
		local before = line_counts[args.buf] or now
		line_counts[args.buf] = now

		local action = pending_action
		pending_action = nil
		if skip_line_delta then
			skip_line_delta = false
			return
		end

		local delta = now - before
		if math.abs(delta) <= vim.o.report then
			return
		end
		local what = delta > 0 and "added" or "removed"
		local text = string.format("%d lines %s", math.abs(delta), what)
		local message = action and (action .. ": " .. text) or text
		vim.schedule(function()
			vim.notify(message)
		end)
	end,
})
return { history_move = history_move }
