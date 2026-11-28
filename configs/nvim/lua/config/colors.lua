-- Colors (re-applied after any colorscheme change)

local colors = {
	bg = "#110d11",
	fg = "#4c444c",
	cursor = "#161217",
	selection = "#161217",
	red = "#eb5065",
	green = "#bb4d1e",
	yellow = "#eeb198",
	blue = "#ea42b4",
	purple = "#ed5ebf",
	cyan = "#df6a38",
	gray = "#161217",
	white = "#eae0e7",
}

local function apply_colors()
	local c = colors

	local function hl(group, spec)
		vim.api.nvim_set_hl(0, group, spec)
	end

	local function hl_all(groups)
		for group, spec in pairs(groups) do
			hl(group, spec)
		end
	end

	-- Terminal ANSI colors
	vim.g.terminal_color_0 = c.bg
	vim.g.terminal_color_1 = c.red
	vim.g.terminal_color_2 = c.green
	vim.g.terminal_color_3 = c.yellow
	vim.g.terminal_color_4 = c.blue
	vim.g.terminal_color_5 = c.purple
	vim.g.terminal_color_6 = c.cyan
	vim.g.terminal_color_7 = c.white
	vim.g.terminal_color_8 = c.gray
	vim.g.terminal_color_9 = c.red
	vim.g.terminal_color_10 = c.green
	vim.g.terminal_color_11 = c.yellow
	vim.g.terminal_color_12 = c.blue
	vim.g.terminal_color_13 = c.purple
	vim.g.terminal_color_14 = c.cyan
	vim.g.terminal_color_15 = c.white

	-- Editor
	hl_all({
		Normal = { fg = c.fg, bg = c.bg },
		NormalFloat = { fg = c.fg, bg = c.bg },
		FloatBorder = { fg = c.gray, bg = c.bg },
		CursorLine = { bg = c.cursor },
		CursorLineNr = { fg = c.blue, bold = true },
		LineNr = { fg = c.fg },
	})

	-- Syntax
	hl_all({
		Comment = { fg = c.fg, italic = true },
		Constant = { fg = c.cyan },
		String = { fg = c.green },
		Character = { fg = c.green },
		Number = { fg = c.cyan },
		Boolean = { fg = c.blue },
		Identifier = { fg = c.fg },
		Function = { fg = c.yellow },
		Statement = { fg = c.purple },
		Keyword = { fg = c.purple },
		Type = { fg = c.blue },
		Operator = { fg = c.fg },
		Delimiter = { fg = c.fg },
		Special = { fg = c.cyan },
		Error = { fg = c.red },
		Todo = { fg = c.yellow, bold = true },
	})

	-- Treesitter
	hl_all({
		["@variable"] = { fg = c.fg },
		["@function"] = { fg = c.yellow },
		["@keyword"] = { fg = c.purple },
		["@type"] = { fg = c.blue },
		["@string"] = { fg = c.green },
		["@constant"] = { fg = c.cyan },
		["@number"] = { fg = c.cyan },
		["@comment"] = { fg = c.fg, italic = true },
	})

	-- Diagnostics
	local diag = { Error = c.red, Warn = c.yellow, Info = c.blue, Hint = c.cyan }
	for name, color in pairs(diag) do
		hl("Diagnostic" .. name, { fg = color })
		hl("DiagnosticUnderline" .. name, { undercurl = true, sp = color })
	end

	-- Telescope
	hl_all({
		TelescopeNormal = { fg = c.fg, bg = c.bg },
		TelescopeBorder = { fg = c.fg, bg = c.bg },
		TelescopeSelection = { fg = c.white, bg = c.selection },
		TelescopeMatching = { fg = c.blue, bold = true },
	})
end

-- Load dynamic Matugen colors
local matugen_file = vim.fn.stdpath("config") .. "/matugen.json"

local function load_matugen_colors()
	local file = io.open(matugen_file, "r")
	if not file then
		return
	end

	local contents = file:read("*a")
	file:close()

	local ok, generated = pcall(vim.json.decode, contents)
	if not ok or type(generated) ~= "table" then
		return
	end

	local aliases = {
		background = "bg",
		foreground = "fg",
	}

	for name, value in pairs(generated) do
		local target = aliases[name] or name
		if colors[target] ~= nil and type(value) == "string" and value:match("^#%x%x%x%x%x%x$") then
			colors[target] = value
		end
	end

	apply_colors()
end

vim.api.nvim_create_autocmd("ColorScheme", {
	callback = apply_colors,
})

vim.cmd("highlight clear")
vim.opt.background = "dark"
load_matugen_colors()
apply_colors()

-- Watch the config directory for Matugen updates
local matugen_watcher = vim.uv.new_fs_event()
local config_dir = vim.fn.stdpath("config")

if matugen_watcher then
	matugen_watcher:start(config_dir, {}, function(err, filename)
		if not err and filename == "matugen.json" then
			vim.schedule(load_matugen_colors)
		end
	end)
end

-- Also reload when returning to Neovim
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
	callback = load_matugen_colors,
})
