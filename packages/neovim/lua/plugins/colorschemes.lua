return {
	{
		-- lze specs need a name
		"trigger_colorscheme",
		lazy = false,
		priority = 1100,
		load = function(_name)
			vim.cmd.colorscheme(nixInfo("vague", "settings", "colorscheme"))
		end,
	},
	{
		-- NOTE: view these names in the info plugin!
		-- :lua nixInfo.lze.debug.display(nixInfo.plugins)
		-- The display function is from lzextras
		"onedarkpro.nvim",
		auto_enable = true, -- <- auto enable is useful here
		colorscheme = { "onedark", "onedark_dark", "onedark_vivid", "onelight" },
	},
	{
		"vim-moonfly-colors",
		auto_enable = true,
		colorscheme = "moonfly",
	},
	{
		"vague-nvim",
		auto_enable = true,
		colorscheme = { "vague" },
	},
}
