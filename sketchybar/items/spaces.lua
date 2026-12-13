local colors = require("colors")
local icon_map = require("helpers.icon_map")

local AEROSPACE = "/opt/homebrew/bin/aerospace"
local SKETCHYBAR = "/etc/profiles/per-user/kai/bin/sketchybar"

local QUERY_CMD = string.format(
	"%s list-workspaces --all --format '%%{workspace}|%%{monitor-appkit-nsscreen-screens-id}|%%{workspace-is-focused}' && printf '__WINDOWS__\\n' && %s list-windows --all --format '%%{workspace}|%%{app-name}'",
	AEROSPACE,
	AEROSPACE
)

-- Module-level state storage (persists between update calls)
local created_workspaces = {}
local workspace_states = {}
local bracket_created = false
local updating = false
local pending_update = false

-- Add aerospace events
sbar.add("event", "aerospace_workspace_change")
sbar.add("event", "aerospace_monitor_change")

-- Natural sort comparator so numeric workspaces (1..9) appear before letters (A..Z)
local function compare_sids(a, b)
	local na, nb = tonumber(a), tonumber(b)
	if na and nb then
		return na < nb
	end
	if na then
		return true
	end
	if nb then
		return false
	end
	return a < b
end

local function sorted_created_sids()
	local sids = {}
	for sid in pairs(created_workspaces) do
		table.insert(sids, sid)
	end
	table.sort(sids, compare_sids)
	return sids
end

local function states_equal(old, new)
	if (old == nil) ~= (new == nil) then
		return false
	end
	if old == nil then
		return true
	end

	return old.drawing == new.drawing
		and old.label_string == new.label_string
		and old.is_focused == new.is_focused
		and old.display == new.display
end

local function ensure_workspace_item(sid, display)
	if created_workspaces[sid] then
		return false
	end

	sbar.add("item", "space." .. sid, {
		position = "left",
		display = display,
		drawing = "off",
		background = {
			corner_radius = 5,
			drawing = "on",
			border_width = 1,
			border_color = colors.TEXT_WHITE,
			height = 23,
			padding_right = 5,
			padding_left = 5,
		},
		icon = {
			string = sid,
			shadow = { drawing = "off" },
			padding_left = 10,
		},
		label = {
			font = "sketchybar-app-font:Regular:16.0",
			padding_right = 20,
			padding_left = 0,
			y_offset = -1,
			shadow = { drawing = "off" },
		},
		click_script = AEROSPACE .. " workspace " .. sid,
	})

	created_workspaces[sid] = true
	workspace_states[sid] = {
		drawing = "off",
		label_string = "",
		is_focused = false,
		display = display,
	}
	return true
end

local function parse_aerospace_state(output)
	local workspaces = {}
	local apps_by_workspace = {}
	local in_windows = false
	local saw_marker = false

	for line in output:gmatch("[^\r\n]+") do
		if line == "__WINDOWS__" then
			in_windows = true
			saw_marker = true
		elseif not in_windows then
			local sid, monitor_id, is_focused = line:match("^([^|]+)|([^|]*)|([^|]+)$")
			if sid then
				workspaces[sid] = {
					display = (monitor_id ~= "" and monitor_id) or "1",
					is_focused = (is_focused == "true"),
				}
			end
		else
			local sid, app_name = line:match("^([^|]+)|(.*)$")
			if sid and app_name and app_name ~= "" then
				apps_by_workspace[sid] = (apps_by_workspace[sid] or " ") .. " " .. icon_map(app_name)
			end
		end
	end

	if not saw_marker then
		return nil
	end

	local new_state = {}
	for sid, ws in pairs(workspaces) do
		local icon_strip = apps_by_workspace[sid]
		if icon_strip ~= nil or ws.is_focused then
			new_state[sid] = {
				drawing = "on",
				label_string = icon_strip or "",
				is_focused = ws.is_focused,
				display = ws.display,
			}
		end
	end

	return new_state
end

-- Function to update all workspace states asynchronously with diff-based optimization
local function update_all_workspaces()
	if updating then
		pending_update = true
		return
	end
	updating = true

	sbar.exec(QUERY_CMD, function(output)
		local new_state = parse_aerospace_state(output or "")
		if new_state then
			local structure_changed = false

			sbar.begin_config()

			-- Create items dynamically in sorted order for any newly seen active workspaces
			local new_sids = {}
			for sid in pairs(new_state) do
				table.insert(new_sids, sid)
			end
			table.sort(new_sids, compare_sids)

			for _, sid in ipairs(new_sids) do
				if ensure_workspace_item(sid, new_state[sid].display) then
					structure_changed = true
				end
			end

			-- Update every known workspace item if its state changed
			for sid in pairs(created_workspaces) do
				local old_ws_state = workspace_states[sid]
				local new_ws_state = new_state[sid]

				if new_ws_state == nil then
					if old_ws_state.drawing == "on" then
						sbar.set("space." .. sid, {
							drawing = "off",
							label = { string = "", color = colors.TEXT_GREY },
							icon = { color = colors.TEXT_GREY },
							background = {
								color = colors.TRANSPARENT,
								border_color = colors.TEXT_WHITE,
							},
						})

						old_ws_state.drawing = "off"
						old_ws_state.label_string = ""
						old_ws_state.is_focused = false
					end
				elseif not states_equal(old_ws_state, new_ws_state) then
					local is_focused = new_ws_state.is_focused
					local fg_color = is_focused and colors.TEXT_WHITE or colors.TEXT_GREY

					sbar.set("space." .. sid, {
						drawing = "on",
						display = new_ws_state.display,
						label = {
							string = new_ws_state.label_string,
							color = fg_color,
						},
						icon = { color = fg_color },
						background = {
							color = is_focused and colors.HIGHLIGHT_BACKGROUND or colors.TRANSPARENT,
							border_color = is_focused and colors.TEXT_GREY or colors.TEXT_WHITE,
						},
					})

					workspace_states[sid] = new_ws_state
				end
			end

			local reorder_items = nil
			if structure_changed then
				local ordered_sids = sorted_created_sids()
				local space_names = {}
				for _, sid in ipairs(ordered_sids) do
					table.insert(space_names, "space." .. sid)
				end

				if bracket_created then
					sbar.remove("spaces")
					bracket_created = false
				end

				if #space_names > 0 then
					sbar.add("bracket", "spaces", space_names, {
						background = {
							color = colors.BACKGROUND,
							corner_radius = 10,
							height = 30,
						},
					})
					bracket_created = true
					if #space_names > 1 then
						reorder_items = space_names
					end
				end
			end

			sbar.end_config()

			if reorder_items then
				sbar.exec(SKETCHYBAR .. " --reorder " .. table.concat(reorder_items, " "))
			end
		end

		updating = false
		if pending_update then
			pending_update = false
			update_all_workspaces()
		end
	end)
end

-- Create space controller item that handles events
local poop = sbar.add("item", "poop", {
	position = "q",
	icon = { string = "💩", padding_left = 20, padding_right = 0, margin_right = 0 },
	label = { drawing = "off", padding_left = 0, margin_left = 0 },
	background = { drawing = "off" },
})

poop:subscribe({
	"aerospace_workspace_change",
	"aerospace_monitor_change",
	"space_windows_change",
	"front_app_switched",
	"display_change",
	"system_woke",
}, function()
	update_all_workspaces()
end)

-- Initial sync
update_all_workspaces()
