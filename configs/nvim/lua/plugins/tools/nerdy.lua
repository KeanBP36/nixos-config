local icons_path = vim.fn.stdpath("data") .. "/glyphnames.json"
local icons_url = "https://raw.githubusercontent.com/ryanoasis/nerd-fonts/master/glyphnames.json"

-- extra search words
local aliases = {
	["md-expansion_card"] = "gpu graphics card",
	["md-expansion_card_variant"] = "gpu graphics card",
	["fa-microchip"] = "gpu cpu chip",
}

local function notify(msg, level)
	vim.notify(msg, level or vim.log.levels.INFO, { title = "Nerd Fonts" })
end

local function read_icons(path)
	local ok, data = pcall(function()
		return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
	end)
	if not ok or type(data) ~= "table" then
		return nil
	end

	local icons = {}
	for name, info in pairs(data) do
		if type(info) == "table" and info.char then
			table.insert(icons, { name = name, char = info.char, code = info.code or "" })
		end
	end
	table.sort(icons, function(a, b)
		return a.name < b.name
	end)
	return #icons > 0 and icons or nil
end

local function download_icons(on_done)
	notify("Downloading icon list...")
	local tmp = icons_path .. ".tmp"
	local ok = pcall(vim.system, { "curl", "-fsSL", "-o", tmp, icons_url }, {}, function(result)
		vim.schedule(function()
			if result.code ~= 0 or not read_icons(tmp) or vim.fn.rename(tmp, icons_path) ~= 0 then
				vim.fn.delete(tmp)
				notify("Icon list download failed", vim.log.levels.ERROR)
				return
			end
			notify("Icon list ready")
			if on_done then
				on_done()
			end
		end)
	end)
	if not ok then
		notify("Could not run curl. Check that it is installed.", vim.log.levels.ERROR)
	end
end

local function all_icons()
	local icons = read_icons(icons_path)
	if not icons then
		download_icons(all_icons)
		return
	end

	vim.ui.select(icons, {
		prompt = "All Nerd Font icons",
		format_item = function(icon)
			return ("%s  %s  U+%s  %s"):format(icon.char, icon.name, icon.code:upper(), aliases[icon.name] or "")
		end,
	}, function(icon)
		if icon then
			vim.api.nvim_put({ icon.char }, "c", true, true)
		end
	end)
end

local function insert_font(name)
	name = vim.trim(name or ""):gsub('["\\]', "")
	if name == "" then
		return
	end
	local fallback = (name:find("Mono") or name:find("Code")) and "monospace" or "sans-serif"
	local css = ('font-family: "%s", %s;'):format(name, fallback)
	vim.api.nvim_put({ css }, "c", true, true)
end

local function choose_font()
	local custom = "Type another font..."
	local fonts, seen = {}, {}

	local function add(name)
		if name and name ~= "" and not seen[name] then
			seen[name] = true
			table.insert(fonts, name)
		end
	end

	for _, name in ipairs({
		"Inter",
		"Roboto",
		"Open Sans",
		"Montserrat",
		"Poppins",
		"Lato",
		"Fira Code",
		"JetBrains Mono",
	}) do
		add(name)
	end

	if vim.fn.executable("fc-list") == 1 then
		-- one family name per installed font file
		for _, name in ipairs(vim.fn.systemlist({ "fc-list", "--format", "%{family[0]}\n" })) do
			add(name)
		end
	end

	table.sort(fonts)
	table.insert(fonts, 1, custom)

	vim.ui.select(fonts, { prompt = "Insert CSS font" }, function(choice)
		if choice == custom then
			vim.ui.input({ prompt = "Font name: " }, insert_font)
		elseif choice then
			insert_font(choice)
		end
	end)
end

return {
	"2kabhishek/nerdy.nvim",
	version = false,
	dependencies = {
		{ "folke/snacks.nvim", opts = { picker = { enabled = true } } },
	},
	cmd = "Nerdy",
	opts = {
		max_recents = 30,
		copy_to_clipboard = false,
	},
	keys = {
		{ "<leader>i", all_icons, desc = "All Nerd Font icons" },
		-- { "<leader>i", "<cmd>Nerdy list<CR>", desc = "Nerdy icons" },
		-- { "<leader>I", "<cmd>Nerdy recents<CR>", desc = "Recent Nerdy icons" },
		{ "<leader>F", choose_font, desc = "Insert CSS font" },
		{
			"<leader>U",
			function()
				download_icons()
			end,
			desc = "Update full icon list",
		},
	},
}
