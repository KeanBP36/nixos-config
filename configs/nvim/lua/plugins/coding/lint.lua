return {
	{
		"mfussenegger/nvim-lint",
		config = function()
			local lint = require("lint")
			lint.linters_by_ft = {
				nix = { "statix" },
				lua = { "luacheck" },
				python = { "ruff" },
				sh = { "shellcheck" },
				bash = { "shellcheck" },
				c = { "cpplint" },
				cpp = { "cpplint" },
				javascript = { "eslint_d" },
				javascriptreact = { "eslint_d" },
				typescript = { "eslint_d" },
				typescriptreact = { "eslint_d" },
				css = { "stylelint" },
				yaml = { "yamllint" },
				markdown = { "markdownlint" },
				dockerfile = { "hadolint" },
				go = { "golangcilint" },
			}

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

			vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
				group = vim.api.nvim_create_augroup("AutomaticLinting", { clear = true }),
				callback = function()
					local names = lint.linters_by_ft[vim.bo.filetype]
					if names then
						lint.try_lint(installed(names))
					end
				end,
			})
		end,
	},
}
