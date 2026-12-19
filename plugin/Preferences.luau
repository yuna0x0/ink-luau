--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

local key = "InkEditorSizesV1"
-- `build` is whether the editor writes the build after a change from outside.
type Sizes = { ui: number, code: number, build: boolean }
local Preferences = {}

function Preferences.read(settings: Plugin): Sizes
	local ok, stored = pcall(settings.GetSetting, settings, key)
	local function read(id: string, default: number, min: number, max: number): number
		local n = if ok and type(stored) == "table" then stored[id] else nil
		return if type(n) == "number" and n == n
			then math.clamp(math.round(n), min, max)
			else default
	end
	local build = if ok and type(stored) == "table" then stored.build else nil
	return {
		ui = read("ui", 16, 14, 21),
		code = read("code", 14, 11, 24),
		build = build ~= false,
	}
end

function Preferences.mount(
	root: Frame,
	gear: TextButton,
	settings: Plugin,
	sizes: Sizes,
	history: {
		available: () -> (boolean, boolean),
		clear: (boolean, boolean) -> (),
	},
	apply: () -> ()
)
	local shield, panel = Controls.dialog(root, "Settings", Language.text("settings"), 490, true)
	local msg = UI.text(panel, "Error", "", UDim2.new(), UDim2.new(), "error", nil, 15)
	local build = UI.frame(panel, "autoBuild", px(16, 151), px(458, 46), "canvas")
	UI.text(build, "Label", Language.text("autoBuild"), px(10, 6), px(405, 24))
	local hint = UI.text(
		build,
		"Hint",
		Language.text("autoBuildHint"),
		px(10, 30),
		px(405, 20),
		"muted",
		nil,
		14
	)
	local switch = UI.button(build, "Switch", "", px(419, 7), px(32, 32), "flat")
	local box = UI.frame(switch, "Box", px(6, 6), px(20, 20), "panel")
	UI.make("UICorner", box, { CornerRadius = UDim.new(0, 4) })
	UI.make("UIStroke", box, { Color = "muted" })
	local mark =
		UI.make("Frame", switch, { Name = "Check", Position = px(6, 4), Size = px(20, 24) })
	Controls.icon(mark, "check", "accent")
	local menu = Controls.menu(shield)
	local clear = UI.button(panel, "clearHistory", "", px(16, 0), px(458, 40), "flat")
	local label = UI.text(clear, "Label", Language.text("clearHistory"), px(10, 0), px(410, 40))
	local arrow = UI.make(
		"Frame",
		clear,
		{ Name = "Arrow", Position = px(419, 4), Size = px(32, 32), Rotation = 90 }
	)
	Controls.icon(arrow, "expand", "muted")
	local function layout()
		local below = Controls.wrap(hint, 10, 30, 405) + 8
		build.Size = px(458, below)
		local bottom = 151 + below + 4
		clear.Position = px(16, bottom)
		local height = math.max(40, Controls.wrap(label, 10, 0, 405) + 8)
		label.Position = px(10, math.floor((height - label.Size.Y.Offset) / 2))
		clear.Size = px(458, height)
		arrow.Position = px(419, math.floor((height - 32) / 2))
		bottom += height
		if msg.Text ~= "" then
			bottom = Controls.wrap(msg, 18, bottom + 6, 454)
		end
		msg.Visible = msg.Text ~= ""
		panel.Size = px(490, bottom + 16)
	end
	local refresh: () -> ()
	local function update()
		refresh()
		apply()
		local ok = pcall(function()
			settings:SetSetting(key, table.clone(sizes))
			local actual = settings:GetSetting(key)
			assert(
				actual
					and actual.ui == sizes.ui
					and actual.code == sizes.code
					and actual.build == sizes.build,
				"Could not verify settings"
			)
		end)
		msg.Text = if ok then "" else Language.text("settingsFailed")
		layout()
	end
	local function control(
		id: string,
		y: number,
		low: number,
		high: number,
		get: () -> number,
		set: (number) -> ()
	)
		local row = UI.frame(panel, id, px(16, y), px(458, 46), "canvas")
		UI.text(row, "Label", Language.text(id), px(10, 0), px(307, 46))
		local minus = Controls.button(root, row, "smaller", px(321, 7), 32)
		local plus = Controls.button(root, row, "larger", px(423, 7), 32)
		local value = UI.text(row, "Value", "", px(353, 0), px(70, 46))
		value.TextXAlignment = Enum.TextXAlignment.Center
		local function adjust(delta: number)
			set(math.clamp(get() + delta, low, high))
			update()
		end
		minus.Activated:Connect(function()
			adjust(-1)
		end)
		plus.Activated:Connect(function()
			adjust(1)
		end)
		return function()
			value.Text = tostring(get())
			minus.Interactable, plus.Interactable = get() > low, get() < high
		end
	end
	local ui = control("uiSize", 51, 14, 21, function()
		return sizes.ui
	end, function(n)
		sizes.ui = n
	end)
	local code = control("codeSize", 101, 11, 24, function()
		return sizes.code
	end, function(n)
		sizes.code = n
	end)
	function refresh()
		ui()
		code()
		mark.Visible = sizes.build
		local find, replace = history.available()
		clear.Interactable = find or replace
		label.TextTransparency = if clear.Interactable then 0 else 0.5
	end
	clear.Activated:Connect(function()
		local find, replace = history.available()
		local function action(query: boolean, value: boolean)
			return function()
				history.clear(query, value)
				refresh()
			end
		end
		menu.show(clear.AbsolutePosition + Vector2.new(0, clear.AbsoluteSize.Y), {
			{ key = "clearFind", disabled = not find, action = action(true, false) },
			{ key = "clearReplace", disabled = not replace, action = action(false, true) },
			{ key = "clearBoth", action = action(true, true) },
		}, 349)
	end)
	shield:GetPropertyChangedSignal("Visible"):Connect(menu.hide)
	switch.Activated:Connect(function()
		sizes.build = not sizes.build
		update()
	end)
	local reset = Controls.button(root, panel, "resetSizes", px(414, 13), 28)
	reset.Activated:Connect(function()
		sizes.ui, sizes.code = 16, 14
		update()
	end)
	gear.Activated:Connect(function()
		refresh()
		layout()
		shield.Visible = true
	end)
	return function()
		return shield.Visible
	end
end

return Preferences
