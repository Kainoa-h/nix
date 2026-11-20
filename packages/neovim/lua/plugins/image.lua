return {
	{
		"image.nvim",
		auto_enable = true,
		event = "DeferredUIEnter",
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
			image.disable()

			Snacks.toggle.new({
				id = "markdown_images",
				name = "Markdown Images",
				get = image.is_enabled,
				set = function(enabled)
					if enabled then
						image.enable()
					else
						image.disable()
					end
				end,
			}):map("<leader>ui")
		end,
	},
}
