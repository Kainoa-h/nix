return {
	{
		"lualine.nvim",
		auto_enable = true,
		event = "DeferredUIEnter",
		beforeAll = function(_)
			vim.g.lualine_laststatus = vim.o.laststatus
			if vim.fn.argc(-1) > 0 then
				vim.o.statusline = " "
			else
				vim.o.laststatus = 0
			end
		end,
		after = function(_)
			local lualine_require = require("lualine_require")
			lualine_require.require = require

			local icons = {
				diagnostics = {
					Error = " ",
					Warn = " ",
					Info = " ",
					Hint = " ",
				},
				git = {
					added = " ",
					modified = " ",
					removed = " ",
				},
			}

			vim.o.laststatus = vim.g.lualine_laststatus

			local hl_cache = {}
			local function get_hl_fg(name)
				if hl_cache[name] == nil then
					local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
					hl_cache[name] = hl.fg and string.format("#%06x", hl.fg) or false
				end
				return { fg = hl_cache[name] or nil }
			end
			vim.api.nvim_create_autocmd("ColorScheme", {
				group = vim.api.nvim_create_augroup("LualineHlCache", { clear = true }),
				callback = function()
					hl_cache = {}
				end,
			})

			local prose_filetypes = {
				markdown = true,
				text = true,
				gitcommit = true,
				org = true,
				tex = true,
				typst = true,
			}

			require("lualine").setup({
				options = {
					theme = "auto",
					globalstatus = vim.o.laststatus == 3,
					component_separators = { left = " ", right = " " },
					section_separators = { left = " ", right = " " },
					disabled_filetypes = {
						statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" },
					},
				},
				sections = {
					lualine_a = { "mode" },
					lualine_b = { "branch" },
					lualine_c = {
						{
							"diagnostics",
							symbols = {
								error = icons.diagnostics.Error,
								warn = icons.diagnostics.Warn,
								info = icons.diagnostics.Info,
								hint = icons.diagnostics.Hint,
							},
						},
						{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
						{ "filename", path = 1, status = true },
					},
					lualine_x = {
						{
							function()
								return require("noice").api.status.command.get()
							end,
							cond = function()
								return package.loaded["noice"] and require("noice").api.status.command.has()
							end,
							color = function()
								return get_hl_fg("Statement")
							end,
						},
						{
							function()
								return require("noice").api.status.mode.get()
							end,
							cond = function()
								return package.loaded["noice"] and require("noice").api.status.mode.has()
							end,
							color = function()
								return get_hl_fg("Constant")
							end,
						},
						{
							"diff",
							symbols = {
								added = icons.git.added,
								modified = icons.git.modified,
								removed = icons.git.removed,
							},
							source = function()
								local gitsigns = vim.b.gitsigns_status_dict
								if gitsigns then
									return {
										added = gitsigns.added,
										modified = gitsigns.changed,
										removed = gitsigns.removed,
									}
								end
							end,
						},
					},
					lualine_y = {
						{ "progress", separator = " ", padding = { left = 1, right = 0 } },
						{ "location", padding = { left = 0, right = 1 } },
					},
				lualine_z = {
					{
						function()
							local wc = vim.fn.wordcount()
							if wc.visual_words then
								return tostring(wc.visual_words) .. " words"
							else
								return tostring(wc.words) .. " words"
							end
						end,
						cond = function()
							return prose_filetypes[vim.bo.filetype] == true
						end,
					},
				},
				},
				inactive_sections = {
					lualine_b = {
						{ "filename", path = 3, status = true },
					},
					lualine_x = { "filetype" },
				},
			})
		end,
	},
}
