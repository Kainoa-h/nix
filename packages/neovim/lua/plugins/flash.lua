return {
	{
		"flash.nvim",
		auto_enable = true,
		keys = {
			{ "f", mode = { "n", "x", "o" } },
			{ "F", mode = { "n", "x", "o" } },
			{ "t", mode = { "n", "x", "o" } },
			{ "T", mode = { "n", "x", "o" } },
		},
		after = function(_)
			require("flash").setup({
				modes = {
					char = {
						jump_labels = "asdfghjklqwertyuiopzcvbnm",
					},
				},
			})
		end,
	},
}
