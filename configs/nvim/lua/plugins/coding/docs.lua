return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			triggers = {
				{ "<leader>", mode = { "n", "v" } },
			},
		},
		config = function(_, opts)
			local wk = require("which-key")
			wk.setup(opts)

			local manuals = {
				-- Config and scripting
				nix = "Nix",
				sh = "Bash",
				bash = "Bash",
				zsh = "Zsh",
				fish = "Fish",
				vim = "Vim",
				cmake = "CMake",
				dockerfile = "Docker",
				terraform = "Terraform",
				yaml = "YAML",
				["yaml.ansible"] = "Ansible",
				json = "JSON",
				xml = "XML",
				svg = "SVG",
				xsd = "XMLSchema",
				xslt = "XSLT",
				elisp = "Elisp",

				-- Programming
				lua = "Lua",
				python = "Python",
				rust = "Rust",
				c = "C",
				cpp = "C++",
				go = "Go",
				kotlin = "Kotlin",
				fennel = "Fennel",

				-- Web
				html = "HTML",
				css = "CSS",
				scss = "Sass",
				less = "Less",
				javascript = "JavaScript",
				javascriptreact = "React",
				typescript = "TypeScript",
				typescriptreact = "React",

				-- Game development
				gdscript = "Godot",
				glsl = "GLSL",
				qml = "Qt",

				-- Prose
				org = "Org",
				markdown = "Markdown",
				text = "Markdown",
			}

			local urls = {
				nix = "https://nixos.org/manual/nix/stable/",
				sh = "https://www.gnu.org/software/bash/manual/",
				bash = "https://www.gnu.org/software/bash/manual/",
				zsh = "https://zsh.sourceforge.io/Doc/",
				fish = "https://fishshell.com/docs/current/",
				vim = "https://vimhelp.org/",
				cmake = "https://cmake.org/cmake/help/latest/",
				dockerfile = "https://docs.docker.com/reference/dockerfile/",
				terraform = "https://developer.hashicorp.com/terraform/docs",
				yaml = "https://yaml.org/spec/",
				["yaml.ansible"] = "https://docs.ansible.com/",
				json = "https://www.json.org/",
				xml = "https://www.w3.org/TR/xml/",
				svg = "https://www.w3.org/TR/SVG2/",
				xsd = "https://www.w3.org/TR/xmlschema11-1/",
				xslt = "https://www.w3.org/TR/xslt-30/",
				elisp = "https://www.gnu.org/software/emacs/manual/html_node/elisp/",

				lua = "https://www.lua.org/manual/5.4/",
				python = "https://docs.python.org/3/",
				rust = "https://doc.rust-lang.org/",
				c = "https://en.cppreference.com/w/c",
				cpp = "https://en.cppreference.com/w/cpp",
				go = "https://go.dev/doc/",
				kotlin = "https://kotlinlang.org/docs/home.html",
				fennel = "https://fennel-lang.org/reference",

				html = "https://developer.mozilla.org/en-US/docs/Web/HTML",
				css = "https://developer.mozilla.org/en-US/docs/Web/CSS",
				scss = "https://sass-lang.com/documentation/",
				less = "https://lesscss.org/",
				javascript = "https://developer.mozilla.org/en-US/docs/Web/JavaScript",
				javascriptreact = "https://react.dev/",
				typescript = "https://www.typescriptlang.org/docs/",
				typescriptreact = "https://react.dev/",

				gdscript = "https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/",
				glsl = "https://registry.khronos.org/OpenGL/specs/gl/GLSLangSpec.4.60.pdf",
				qml = "https://doc.qt.io/qt-6/qtqml-index.html",

				org = "https://orgmode.org/manual/",
				markdown = "https://www.markdownguide.org/",
				text = "https://vale.sh/docs/",
			}

			local function telescope_search(query, title)
				require("telescope.builtin").help_tags({
					prompt_title = title or "Documentation Search",
					default_text = query or "",
				})
			end

			-- Current line documentation search
			local function line_docs()
				local line = vim.api.nvim_get_current_line()
				line = line:gsub("^%s+", ""):gsub("%s+$", "")

				if line == "" then
					vim.notify("Current line is empty", vim.log.levels.WARN)
					return
				end

				-- Prefer the first meaningful identifier on the line.
				local words = {}
				for word in line:gmatch("[%w_%.%-]+") do
					if #word > 1 then
						table.insert(words, word)
					end
				end

				local query = table.concat(words, " ")

				telescope_search(query, "Documentation: Current Line")
			end

			-- Word under cursor documentation
			local function word_docs()
				local word = vim.fn.expand("<cword>")

				if word == "" then
					vim.notify("No word under cursor", vim.log.levels.WARN)
					return
				end

				local clients = vim.lsp.get_clients({ bufnr = 0 })

				if #clients > 0 then
					vim.lsp.buf.hover()
				else
					telescope_search(word, "Documentation: " .. word)
				end
			end

			-- Language documentation search
			local function language_docs()
				local ft = vim.bo.filetype
				local language = manuals[ft]

				if not language then
					vim.notify("No documentation mapping for " .. ft, vim.log.levels.WARN)
					return
				end

				telescope_search(language, language .. " Documentation")
			end

			-- Official online documentation
			local function web_docs()
				local ft = vim.bo.filetype
				local url = urls[ft]

				if not url then
					vim.notify("No documentation URL for " .. ft, vim.log.levels.WARN)
					return
				end

				vim.ui.open(url)
			end

			-- All Neovim documentation
			local function all_docs()
				require("telescope.builtin").help_tags({
					prompt_title = "All Documentation",
				})
			end

			wk.add({
				{ "<leader>D", group = "Documentation" },

				{
					"<leader>Dl",
					line_docs,
					desc = "Current Line Documentation",
				},

				{
					"<leader>Dw",
					word_docs,
					desc = "Word / Symbol Documentation",
				},

				{ "<leader>Dd", group = "Language Documentation" },

				{
					"<leader>Ddn",
					language_docs,
					desc = "Search Language Docs in Neovim",
				},

				{
					"<leader>Ddw",
					web_docs,
					desc = "Open Language Docs in Browser",
				},

				{
					"<leader>DD",
					all_docs,
					desc = "Search All Documentation",
				},
			})
		end,
	},
}
