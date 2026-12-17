return {
	{
		"image.nvim",
		lazy = true,
		auto_enable = true,
		beforeAll = function(_)
			vim.schedule(function()
				if not _G.Snacks then
					return
				end
				Snacks.toggle.new({
					id = "markdown_images",
					name = "Markdown Images",
					get = function()
						local image = package.loaded["image"]
						return image ~= nil and image.is_enabled()
					end,
					set = function(enabled)
						if enabled then
							nixInfo.lze.trigger_load("image.nvim")
							require("image").enable()
						elseif package.loaded["image"] then
							package.loaded["image"].disable()
						end
					end,
				}):map("<leader>ui")
			end)
		end,
		after = function(plugin)
			local image = require("image")
			image.setup({
				backend = "kitty",
				processor = "magick_cli",
				integrations = {
					markdown = {
						enabled = true,
					},
					asciidoc = {
						enabled = false,
					},
					neorg = {
						enabled = false,
					},
					rst = {
						enabled = false,
					},
					typst = {
						enabled = false,
					},
					html = {
						enabled = false,
					},
					css = {
						enabled = false,
					},
				},
				scale_factor = 2.0,
				editor_only_render_when_focused = true, -- auto show/hide images when the editor gains/looses focus
				tmux_show_only_in_active_window = true, -- auto show/hide images in the correct Tmux window (needs visual-activity off)
			})
		end,
	},
}
