return {
	{
		"blink.cmp",
		auto_enable = true,
		event = { "InsertEnter", "CmdlineEnter" },
		dep_of = { "nvim-lspconfig" },
		after = function(_)
			require("blink.cmp").setup({
				-- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
				-- See :h blink-cmp-config-keymap for configuring keymaps
				keymap = {
					preset = "enter",
				},
				cmdline = {
					enabled = true,
					completion = {
						list = {
							selection = {
								preselect = false,
								auto_insert = false,
							},
						},
						menu = {
							auto_show = true,
						},
					},
					sources = function()
						local type = vim.fn.getcmdtype()
						-- Search forward and backward
						if type == "/" or type == "?" then
							return { "buffer" }
						end
						-- Commands
						if type == ":" or type == "@" then
							return { "cmdline" }
						end
						return {}
					end,
				},
				fuzzy = {
					sorts = {
						"exact",
						-- defaults
						"score",
						"sort_text",
					},
				},
				signature = {
					enabled = true,
					window = {
						show_documentation = true,
					},
				},
				completion = {
					menu = {
						draw = {
							treesitter = { "lsp" },
							components = {
								label = {
									text = function(ctx)
										return require("colorful-menu").blink_components_text(ctx)
									end,
									highlight = function(ctx)
										return require("colorful-menu").blink_components_highlight(ctx)
									end,
								},
							},
						},
					},
					documentation = {
						auto_show = true,
					},
				},
				sources = {
					default = { "lsp", "path", "buffer" },
					per_filetype = {
						codecompanion = { inherit_defaults = true, "codecompanion" },
					},
					providers = {
						codecompanion = {
							name = "CodeCompanion",
							module = "codecompanion.providers.completion.blink",
							score_offset = 10,
						},
						path = {
							score_offset = 50,
						},
						lsp = {
							score_offset = 40,
						},
					},
				},
			})
		end,
	},
}
