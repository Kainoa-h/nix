return {
	{
		"codecompanion.nvim",
		auto_enable = true,
		cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
		beforeAll = function(_)
			vim.cmd([[cab cc CodeCompanionChat]])
		end,
		keys = {
			{
				"<leader><C-a>",
				"<cmd>CodeCompanionActions<cr>",
				mode = { "n", "v" },
				desc = "CC Actions",
			},
			{
				"<leader>a",
				function()
					require("codecompanion").toggle({})
				end,
				mode = { "n", "v" },
				desc = "CC Chat",
			},
			{
				"ga",
				"<cmd>CodeCompanionChat Add<cr>",
				mode = "v",
				desc = "CC Add",
			},
		},
		after = function(_)
			require("codecompanion").setup({
				adapters = {
					acp = {
						agy = function()
							return require("codecompanion.adapters").extend("cursor_cli", {
								name = "agy",
								formatted_name = "Antigravity",
								commands = {
									default = { "agy", "acp" },
								},
							})
						end,
						opencode2 = function()
							return require("codecompanion.adapters").extend("opencode", {
								name = "opencode2",
								formatted_name = "OpenCode",
								commands = {
									default = { "opencode2", "acp" },
								},
							})
						end,
						codex = function()
							return require("codecompanion.adapters").extend("codex", {
								defaults = {
									auth_method = "chat-gpt",
								},
							})
						end,
					},
				},
				interactions = {
					chat = {
							adapter = "codex",
					},
				},
				display = {
					chat = {
						window = {
							layout = "float",
							width = function()
								return vim.o.columns >= 160 and 100 or 0.9
							end,
							height = function()
								return vim.o.lines
							end,
							relative = "editor",
						},
					},
				},
			})
		end,
	},
}
