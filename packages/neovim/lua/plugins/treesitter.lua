return {
	{
		"nvim-treesitter",
		lazy = false,
		auto_enable = true,
		after = function(plugin)
			-- ensure folds are open to begin with without resetting on every FileType
			vim.o.foldlevel = 99
			vim.o.foldlevelstart = 99

			local ts_group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true })

			---@param win integer
			local function enable_ts_folds(win)
				vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
				vim.wo[win][0].foldmethod = "expr"
			end

			---@param buf integer
			---@param language string
			local function treesitter_try_attach(buf, language)
				-- check if parser exists and load it
				if not vim.treesitter.language.add(language) then
					return false
				end
				-- enables syntax highlighting and other treesitter features
				vim.treesitter.start(buf, language)

				-- enables treesitter based folds strictly local to windows showing buf
				vim.b[buf].ts_folds = true
				for _, win in ipairs(vim.fn.win_findbuf(buf)) do
					enable_ts_folds(win)
				end

				-- enables treesitter based indentation
				vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

				return true
			end

			vim.api.nvim_create_autocmd("BufWinEnter", {
				group = ts_group,
				callback = function(args)
					if vim.b[args.buf].ts_folds then
						enable_ts_folds(vim.api.nvim_get_current_win())
					end
				end,
			})

			local installable_parsers = not nixInfo.isNix and require("nvim-treesitter").get_available() or {}
			vim.api.nvim_create_autocmd("FileType", {
				group = ts_group,
				callback = function(args)
					local buf, filetype = args.buf, args.match
					local language = vim.treesitter.language.get_lang(filetype)
					if not language then
						return
					end

					if not treesitter_try_attach(buf, language) and not nixInfo.isNix then
						if vim.tbl_contains(installable_parsers, language) then
							-- not already installed, so try to install them via nvim-treesitter if possible
							require("nvim-treesitter").install(language):await(function()
								treesitter_try_attach(buf, language)
							end)
						end
					end
				end,
			})
		end,
	},
	{
		"nvim-treesitter-textobjects",
		auto_enable = true,
		keys = {
			{
				"am",
				function()
					require("nvim-treesitter-textobjects.select").select_textobject("@function.outer", "textobjects")
				end,
				mode = { "x", "o" },
			},
			{
				"im",
				function()
					require("nvim-treesitter-textobjects.select").select_textobject("@function.inner", "textobjects")
				end,
				mode = { "x", "o" },
			},
			{
				"ac",
				function()
					require("nvim-treesitter-textobjects.select").select_textobject("@class.outer", "textobjects")
				end,
				mode = { "x", "o" },
			},
			{
				"ic",
				function()
					require("nvim-treesitter-textobjects.select").select_textobject("@class.inner", "textobjects")
				end,
				mode = { "x", "o" },
			},
			{
				"as",
				function()
					require("nvim-treesitter-textobjects.select").select_textobject("@local.scope", "locals")
				end,
				mode = { "x", "o" },
			},
		},
		after = function(plugin)
			require("nvim-treesitter-textobjects").setup({
				select = {
					-- Automatically jump forward to textobj, similar to targets.vim
					lookahead = true,
					-- You can choose the select mode (default is charwise 'v')
					--
					-- Can also be a function which gets passed a table with the keys
					-- * query_string: eg '@function.inner'
					-- * method: eg 'v' or 'o'
					-- and should return the mode ('v', 'V', or '<c-v>') or a table
					-- mapping query_strings to modes.
					selection_modes = {
						["@parameter.outer"] = "v", -- charwise
						["@function.outer"] = "V", -- linewise
						-- ['@class.outer'] = '<c-v>', -- blockwise
					},
					-- If you set this to `true` (default is `false`) then any textobject is
					-- extended to include preceding or succeeding whitespace. Succeeding
					-- whitespace has priority in order to act similarly to eg the built-in
					-- `ap`.
					--
					-- Can also be a function which gets passed a table with the keys
					-- * query_string: eg '@function.inner'
					-- * selection_mode: eg 'v'
					-- and should return true of false
					include_surrounding_whitespace = false,
				},
			})

			-- NOTE: for more textobjects options, see the following link.
			-- This template is using the new `main` branch of the repo.
			-- https://github.com/nvim-treesitter/nvim-treesitter-textobjects/tree/main
		end,
	},
}
