return {
	{
		"mfussenegger/nvim-lint",
		lazy = false,
		config = function()
			local lint = require("lint")
			local parser = require("lint.parser")

			-- Always keep the left column visible
			vim.o.signcolumn = "yes"
			vim.wo.signcolumn = "yes"

			-- Colors for each severity
			local function set_colors()
				local red = { fg = "#ff5555", ctermfg = 196 }
				local yellow = { fg = "#f1fa8c", ctermfg = 228 }
				local blue = { fg = "#8be9fd", ctermfg = 117 }

				for _, group in ipairs({
					"DiagnosticError",
					"DiagnosticSignError",
					"DiagnosticVirtualTextError",
					"DiagnosticFloatingError",
				}) do
					vim.api.nvim_set_hl(0, group, red)
				end
				for _, group in ipairs({
					"DiagnosticWarn",
					"DiagnosticSignWarn",
					"DiagnosticVirtualTextWarn",
					"DiagnosticFloatingWarn",
				}) do
					vim.api.nvim_set_hl(0, group, yellow)
				end
				for _, group in ipairs({
					"DiagnosticInfo",
					"DiagnosticSignInfo",
					"DiagnosticVirtualTextInfo",
					"DiagnosticFloatingInfo",
				}) do
					vim.api.nvim_set_hl(0, group, blue)
				end

				vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { undercurl = true, sp = "#ff5555" })
				vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn", { undercurl = true, sp = "#f1fa8c" })
				vim.api.nvim_set_hl(0, "DiagnosticUnderlineInfo", { undercurl = true, sp = "#8be9fd" })
			end

			set_colors()

			vim.api.nvim_create_autocmd("ColorScheme", {
				group = vim.api.nvim_create_augroup("DiagnosticColors", { clear = true }),
				callback = set_colors,
			})

			-- Code linters show errors only. Prose linters (writing in .org,
			-- .md and .txt files) keep warnings and suggestions too, because
			-- almost every grammar and style finding is below error level.
			local prose_linters = { "vale", "typos" }
			local keep_all = {}
			for _, name in ipairs(prose_linters) do
				keep_all[lint.get_namespace(name)] = true
			end

			if not vim.g.security_filter_applied then
				vim.g.security_filter_applied = true

				local original_set = vim.diagnostic.set

				vim.diagnostic.set = function(namespace, bufnr, diagnostics, opts)
					if keep_all[namespace] then
						return original_set(namespace, bufnr, diagnostics, opts)
					end

					local kept = vim.tbl_filter(function(d)
						return d.severity == vim.diagnostic.severity.ERROR
					end, diagnostics)

					return original_set(namespace, bufnr, kept, opts)
				end
			end

			-- Diagnostic display
			vim.diagnostic.config({
				virtual_text = {
					prefix = "■",
					spacing = 4,
				},
				underline = true,
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = "E",
						[vim.diagnostic.severity.WARN] = "W",
						[vim.diagnostic.severity.INFO] = "I",
						[vim.diagnostic.severity.HINT] = "H",
					},
				},
				update_in_insert = false,
				severity_sort = true,
				float = {
					border = "rounded",
					source = true,
				},
			})

			-- Linters by filetype
			lint.linters_by_ft = {
				-- Config and scripting
				nix = { "statix" },
				sh = { "shellcheck" },
				bash = { "shellcheck" },
				zsh = { "zsh" },
				fish = { "fish" },
				vim = { "vint" },
				cmake = { "cmakelint" },
				dockerfile = { "hadolint" },
				terraform = { "tflint" },
				yaml = { "yamllint" },
				["yaml.ansible"] = { "ansible_lint" },
				json = { "jq" },
				xml = { "xmllint" },
				svg = { "xmllint" },
				xsd = { "xmllint" },
				xslt = { "xmllint" },
				elisp = { "checkdoc" },

				-- Languages
				lua = { "luacheck" },
				python = { "ruff" },
				rust = { "clippy" },
				c = { "clangtidy" },
				cpp = { "clangtidy" },
				go = { "golangcilint" },
				kotlin = { "ktlint" },
				fennel = { "fennel" },

				-- Web
				html = { "htmlhint" },
				css = { "stylelint" },
				scss = { "stylelint" },
				less = { "stylelint" },
				javascript = { "eslint_d" },
				javascriptreact = { "eslint_d" },
				typescript = { "eslint_d" },
				typescriptreact = { "eslint_d" },

				-- Game and mod dev
				gdscript = { "gdlint" }, -- Godot
				glsl = { "glslc" }, -- shaders (needs .vert/.frag/.comp style extensions)
				qml = { "qmllint" },

				-- Prose
				org = { "vale", "typos" },
				markdown = { "markdownlint", "vale", "typos" },
				text = { "vale", "typos" },
			}

			-- C/C++: run analyzer without noisy memset/memcpy check
			lint.linters.clangtidy.args = {
				"--quiet",
				"--checks=-*,clang-analyzer-*,-clang-analyzer-security.insecureAPI.DeprecatedOrUnsafeBufferHandling",
			}

			-- Python: enable Ruff security rules
			table.insert(lint.linters.ruff.args, 2, "--extend-select=S")

			-- Prose: Vale config generated automatically.
			-- Spelling is left to typos (fewer false positives on names and
			-- jargon). Vale handles grammar and style, using the proselint and
			-- write-good rule sets once they have been downloaded with :ValeSync.
			local vale_dir = vim.fn.stdpath("data") .. "/vale"
			local vale_config = vale_dir .. "/vale.ini"
			vim.fn.mkdir(vale_dir .. "/styles", "p")

			local function write_vale_config()
				local styles = { "Vale" }

				for _, style in ipairs({ "proselint", "write-good" }) do
					if vim.fn.isdirectory(vale_dir .. "/styles/" .. style) == 1 then
						table.insert(styles, style)
					end
				end

				vim.fn.writefile({
					"StylesPath = " .. vale_dir .. "/styles",
					"MinAlertLevel = warning",
					"Packages = proselint, write-good",
					"",
					"[*.{org,md,txt}]",
					"BasedOnStyles = " .. table.concat(styles, ", "),
					"Vale.Spelling = NO",
					"Vale.Terms = NO",
				}, vale_config)
			end

			write_vale_config()
			table.insert(lint.linters.vale.args, 1, "--config=" .. vale_config)

			vim.api.nvim_create_user_command("ValeSync", function()
				if vim.fn.executable("vale") ~= 1 then
					vim.notify("vale is not installed", vim.log.levels.ERROR)
					return
				end

				vim.system(
					{ "vale", "--config=" .. vale_config, "sync" },
					{ text = true },
					vim.schedule_wrap(function(result)
						write_vale_config()

						if result.code == 0 then
							vim.notify("Vale styles synced")
						else
							vim.notify("Vale sync failed:\n" .. (result.stderr or ""), vim.log.levels.ERROR)
						end
					end)
				)
			end, { desc = "Download the Vale prose styles" })

			-- Rust: cargo clippy (project-wide, so it only runs on save)
			lint.linters.clippy = {
				cmd = "cargo",
				stdin = false,
				append_fname = false,
				args = {
					"clippy",
					"--quiet",
					"--message-format=json",
					function()
						local root = vim.fs.root(0, "Cargo.toml") or "."
						return "--manifest-path=" .. root .. "/Cargo.toml"
					end,
				},
				stream = "stdout",
				ignore_exitcode = true,
				parser = function(output, bufnr)
					local severity = vim.diagnostic.severity
					local levels = {
						error = severity.ERROR,
						warning = severity.WARN,
						note = severity.INFO,
						help = severity.HINT,
					}
					local bufname = vim.api.nvim_buf_get_name(bufnr)
					local diagnostics = {}

					for line in vim.gsplit(output, "\n", { trimempty = true }) do
						local ok, msg = pcall(vim.json.decode, line)
						local m = ok and type(msg) == "table" and msg.reason == "compiler-message" and msg.message
							or nil

						if m and levels[m.level] then
							for _, span in ipairs(m.spans or {}) do
								if span.is_primary and vim.endswith(bufname, span.file_name) then
									table.insert(diagnostics, {
										lnum = span.line_start - 1,
										end_lnum = span.line_end - 1,
										col = span.column_start - 1,
										end_col = span.column_end - 1,
										message = m.message,
										code = m.code and m.code.code or nil,
										severity = levels[m.level],
										source = "clippy",
									})
									break
								end
							end
						end
					end

					return diagnostics
				end,
			}

			-- XML (also useful for mod configs and SVG): xmllint syntax check
			lint.linters.xmllint = {
				cmd = "xmllint",
				stdin = true,
				append_fname = false,
				args = { "--noout", "-" },
				stream = "stderr",
				ignore_exitcode = true,
				parser = parser.from_errorformat("%f:%l: %m", {
					source = "xmllint",
					severity = vim.diagnostic.severity.ERROR,
				}),
			}

			-- Custom qmllint parser
			lint.linters.qmllint = {
				cmd = "qmllint",
				stdin = false,
				args = { "--json", "-" },
				stream = "stdout",
				ignore_exitcode = true,
				parser = function(output)
					if output == "" then
						return {}
					end

					local ok, data = pcall(vim.json.decode, output)
					if not ok then
						return {}
					end

					local diagnostics = {}

					for _, file in ipairs(data.files or {}) do
						-- "warnings" is qmllint's JSON key; syntax errors are listed there
						for _, item in ipairs(file.warnings or {}) do
							-- Only syntax errors are retained
							if item.id == "syntax" then
								table.insert(diagnostics, {
									lnum = math.max((item.line or 1) - 1, 0),
									col = math.max((item.column or 1) - 1, 0),
									end_lnum = math.max((item.line or 1) - 1, 0),
									end_col = math.max((item.column or 1) - 1, 0) + (item.length or 0),
									message = item.message,
									code = item.id,
									severity = vim.diagnostic.severity.ERROR,
									source = "qmllint",
								})
							end
						end
					end

					return diagnostics
				end,
			}

			-- Check whether a linter executable is installed
			local function installed(names)
				return vim.tbl_filter(function(name)
					local linter = lint.linters[name]

					if type(linter) == "function" then
						linter = linter()
					end

					local exe = linter and linter.cmd

					if type(exe) == "function" then
						exe = exe()
					end

					return exe and vim.fn.executable(exe) == 1
				end, names)
			end

			-- Filetypes that are too slow to lint on every keystroke or buffer enter
			local save_only = { rust = true }

			-- Automatic linting
			vim.api.nvim_create_autocmd({
				"BufEnter",
				"BufWritePost",
				"InsertLeave",
			}, {
				group = vim.api.nvim_create_augroup("AutomaticLinting", {
					clear = true,
				}),
				callback = function(args)
					local ft = vim.bo.filetype
					local configured = lint.linters_by_ft[ft]

					if not configured then
						return
					end

					if save_only[ft] and args.event ~= "BufWritePost" then
						return
					end

					local names = vim.list_extend({}, configured)

					-- GitHub Actions workflows
					if ft == "yaml" and vim.fn.expand("%:p"):find("/%.github/workflows/") then
						table.insert(names, "actionlint")
					end

					lint.try_lint(installed(names))
				end,
			})

			-- Show diagnostic details
			vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, {
				desc = "Show diagnostic",
			})
		end,
	},
}
