vim.g.firenvim_config = {
	localSettings = {
			['.*'] = {
					takeover = "never",
					selector = "",
			}
	}
}

local specs = {
	{ import = "plugins.colorschemes" },
	{ import = "plugins.flash" },
	{ import = "plugins.firenvim" },
	{
		"nvim-surround",
		auto_enable = true,
		event = "DeferredUIEnter",
		after = function(plugin)
			require("nvim-surround").setup()
			vim.keymap.set("x", "gsa", "<Plug>(nvim-surround-visual)", { desc = "Add Surround" })
			vim.keymap.set("n", "gsa", "<Plug>(nvim-surround-normal)", { desc = "Add Surround Motion" })
			vim.keymap.set("n", "gsd", "<Plug>(nvim-surround-delete)", { desc = "Delete Surround" })
		end,
	},
}

if not vim.g.started_by_firenvim then
	vim.list_extend(specs, {
		{ import = "plugins.snacks" },
		{ import = "plugins.lsp" },
		{ import = "plugins.treesitter" },
		{ import = "plugins.conform" },
		{ import = "plugins.lint" },
		{ import = "plugins.blink" },
		{ import = "plugins.lualine" },
		{ import = "plugins.noice" },
		{ import = "plugins.gitsigns" },
		{ import = "plugins.bufferline" },
		{ import = "plugins.render-markdown" },
		{ import = "plugins.context_vt" },
		{ import = "plugins.venv-selector" },
		{ import = "plugins.codecompanion" },
		{ import = "plugins.image" },
		{
			"yanky.nvim",
			auto_enable = true,
			event = "DeferredUIEnter",
			keys = {
				{
					"<leader>P",
					function()
						Snacks.picker.yanky()
					end,
					mode = "n",
					desc = "Yank History"
				},
			},
			after = function(_)
				require("yanky").setup({
					-- generally just don't want yanky syncing with system clipboard
					system_clipboard = { sync_with_ring = false },
					-- Rex accepts OSC 52 writes, but reads time out.
					-- Yanky tries to read after a write to update its histroy
					-- This prevents yanky from reading, so that OSC 52 clipboard writes don't trigger a read that will timeout
					-- Allowing OSC 52 writes via `<leader>y` without yanky triggering a read which times out
					ring = vim.env.REX_BLOCK and { ignore_registers = { "_", "+", "*" } } or nil,
				})
			end,
		},
		{
			"todo-comments.nvim",
			auto_enable = true,
			event = { "BufReadPost", "BufNewFile" },
			keys = {
				{
					"<leader>st",
					function()
						require("snacks").picker.todo_comments()
					end,
					desc = "Todo",
				},
			},
			after = function(_)
				require("todo-comments").setup({})
			end,
		},
		{
			"colorful-menu.nvim",
			auto_enable = true,
			on_plugin = { "blink.cmp" },
		},
		{
			"vim-startuptime",
			auto_enable = true,
			cmd = { "StartupTime" },
			before = function(_)
				vim.g.startuptime_event_width = 0
				vim.g.startuptime_tries = 10
				vim.g.startuptime_exe_path = nixInfo(vim.v.progpath, "progpath")
			end,
		},
		{
			"fidget.nvim",
			auto_enable = true,
			event = "LspAttach",
			after = function(plugin)
				require("fidget").setup({})
			end,
		},
		{
			"mini.icons",
			auto_enable = true,
			on_require = { "mini.icons", "nvim-web-devicons" },
			dep_of = { "lualine.nvim", "bufferline.nvim", "render-markdown.nvim", "which-key.nvim", "mini.files" },
			after = function(_)
				require("mini.icons").setup()
				require("mini.icons").mock_nvim_web_devicons()
			end,
		},
		{
			"mini.files",
			auto_enable = true,
			keys = {
				{ "<leader>fm", "<cmd>lua MiniFiles.open()<CR>", desc = "Mini Files" },
				{
					"<leader>fd",
					function()
						local name = vim.api.nvim_buf_get_name(0)
						MiniFiles.open(name ~= "" and name or nil)
					end,
					desc = "Mini Files in dir",
				},
			},
			after = function(plugin)
				require("mini.files").setup({})
			end,
		},
		{
			"which-key.nvim",
			auto_enable = true,
			event = "DeferredUIEnter",
			after = function(plugin)
				require("which-key").setup({
					preset = "helix",
				})
				require("which-key").add({
					{ "<leader><leader>", group = "buffer commands" },
					{ "<leader><leader>_", hidden = true },
					{ "<leader>c", group = "[c]ode" },
					{ "<leader>cl", group = "Framework LSPs" },
					{ "<leader>c_", hidden = true },
					{ "<leader>d", group = "[d]ocument" },
					{ "<leader>d_", hidden = true },
					{ "<leader>g", group = "[g]it" },
					{ "<leader>g_", hidden = true },
					{ "<leader>m", group = "[m]arkdown" },
					{ "<leader>m_", hidden = true },
					{ "<leader>r", group = "[r]ename" },
					{ "<leader>r_", hidden = true },
					{ "<leader>s", group = "[s]earch" },
					{ "<leader>sn", group = "noice" },
					{ "<leader>t", group = "[t]oggles" },
					{ "<leader>t_", hidden = true },
				})
			end,
		},
	})
end

return specs
