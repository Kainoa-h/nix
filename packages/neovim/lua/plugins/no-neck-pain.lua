return {
	{
		"no-neck-pain.nvim",
		auto_enable = true,
		cmd = "NoNeckPain",
		keys = {
			{ "<leader>bg", "<CMD>NoNeckPain<CR>", desc = "No Neck Pain" },
		},
		after = function(plugin)
			require("no-neck-pain").setup({
				width = 100,
				buffers = {
					right = { enabled = false },
				}
			})
		end
	}
}
