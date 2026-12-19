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

type History = {
	counts: () -> (number, number),
	clear: (boolean, boolean) -> (),
}

local function checkbox(row: TextButton, x: number, y: number)
	local box = UI.frame(row, "Box", px(x, y), px(20, 20), "canvas")
	UI.make("UICorner", box, { CornerRadius = UDim.new(0, 4) })
	local border = UI.make("UIStroke", box, {})
	local mark = UI.make("Frame", box, { Name = "Check", Size = px(20, 20) })
	Controls.icon(mark, "check", "primaryText")
	return function(checked: boolean)
		mark.Visible = checked
		UI.paint(box, "BackgroundColor3", if checked then "primary" else "canvas")
		UI.paint(border, "Color", if checked then "primary" else "muted")
		border.Transparency = if row.Interactable then 0 else 0.6
	end
end

local function enabled(button: TextButton, active: boolean)
	button.Interactable = active
	button.TextTransparency = if active then 0 else 0.5
end

-- Replace the settings panel inside the same shield. Only confirmation clears entries.
local function historyDialog(shield: TextButton, history: History, back: () -> ())
	local page = UI.frame(shield, "History", UDim2.fromScale(0.5, 0.5), px(410, 0), "panel")
	page.AnchorPoint = Vector2.new(0.5, 0.5)
	page.Visible = false
	UI.make("UICorner", page, { CornerRadius = UDim.new(0, 8) })
	UI.text(
		page,
		"Title",
		Language.text("clearHistory"),
		px(18, 12),
		px(374, 30),
		"text",
		Enum.Font.BuilderSansBold,
		20
	)
	local actions = UI.row(page, "Actions", UDim2.new(), px(374, 34), 8)
	local list = actions:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	list.HorizontalAlignment = Enum.HorizontalAlignment.Right
	local cancel = UI.fit(actions, "Cancel", Language.text("cancel"), 34)
	local confirm = UI.fit(actions, "Clear", Language.text("clear"), 34, "danger")
	for _, button in { cancel, confirm } do
		UI.make("UISizeConstraint", button, { MinSize = Vector2.new(84, 34) })
	end
	local selected: { [string]: boolean } = { find = false, replace = false }
	local function option(id: "find" | "replace")
		local row = UI.button(page, id, "", UDim2.new(), px(390, 40), "flat")
		UI.make("UICorner", row, { CornerRadius = UDim.new(0, 5) })
		local label = UI.text(row, "Label", "", px(42, 0), px(338, 40))
		local check = checkbox(row, 10, 10)
		local function selectRow(value: boolean)
			selected[id] = value
			check(value)
			enabled(confirm, selected.find or selected.replace)
		end
		row.Activated:Connect(function()
			selectRow(not selected[id])
		end)
		return function(y: number, n: number)
			row.Position = px(10, y)
			row.Interactable = n > 0
			label.Text = Language.text(id) .. " (" .. tostring(n) .. ")"
			label.TextTransparency = if n > 0 then 0 else 0.5
			selectRow(n > 0)
		end
	end
	local setFind = option("find")
	local setReplace = option("replace")
	local function dismiss()
		page.Visible = false
		back()
	end
	cancel.Activated:Connect(dismiss)
	confirm.Activated:Connect(function()
		history.clear(selected.find, selected.replace)
		dismiss()
	end)
	shield.InputBegan:Connect(function(input)
		if page.Visible and input.KeyCode == Enum.KeyCode.Escape then
			dismiss()
		end
	end)
	return function()
		local queries, values = history.counts()
		local top = 48
		setFind(top, queries)
		setReplace(top + 40, values)
		actions.Position = px(18, top + 94)
		page.Size = px(410, top + 146)
		page.Visible = true
	end
end

function Preferences.mount(
	root: Frame,
	gear: TextButton,
	settings: Plugin,
	sizes: Sizes,
	history: History,
	apply: () -> ()
)
	local shield, panel = Controls.dialog(root, "Settings", Language.text("settings"), 512, true)
	local msg = UI.text(panel, "Error", "", UDim2.new(), UDim2.new(), "error", nil, 15)
	UI.frame(panel, "Divider", px(18, 139), px(476, 1), "line")
	local build = UI.frame(panel, "autoBuild", px(18, 151), px(476, 46), "panel")
	local title = UI.text(build, "Label", Language.text("autoBuild"), UDim2.new(), UDim2.new())
	local switch = UI.button(build, "Switch", "", UDim2.new(1, -26, 0.5, 0), px(32, 32), "flat")
	switch.AnchorPoint = Vector2.new(0, 0.5)
	local mark = checkbox(switch, 6, 6)
	local divider = UI.frame(panel, "HistoryDivider", UDim2.new(), px(476, 1), "line")
	local label =
		UI.text(panel, "HistoryLabel", Language.text("fieldHistory"), UDim2.new(), UDim2.new())
	local status = UI.text(panel, "HistoryStatus", "", UDim2.new(), UDim2.new(), "muted", nil, 14)
	local clear =
		UI.button(panel, "clearHistory", Language.text("clear") .. "…", UDim2.new(), px(104, 34))
	local function layout()
		local below = math.max(32, Controls.wrap(title, 0, 0, 438))
		title.Position = px(0, math.floor((below - title.Size.Y.Offset) / 2))
		build.Size = px(476, below)
		divider.Position = px(18, 163 + below)
		local top = 175 + below
		local bottom = Controls.wrap(label, 18, top, 358)
		bottom = Controls.wrap(status, 18, bottom + 2, 358)
		clear.Position = px(390, math.floor((top + bottom - 34) / 2))
		if msg.Text ~= "" then
			bottom = Controls.wrap(msg, 18, bottom + 6, 476)
		end
		msg.Visible = msg.Text ~= ""
		panel.Size = px(512, bottom + 16)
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
		local row = UI.frame(panel, id, px(18, y), px(476, 40), "panel")
		UI.text(row, "Label", Language.text(id), px(0, 0), px(338, 40))
		local stepper = UI.frame(row, "Stepper", px(356, 3), px(120, 34), "canvas")
		UI.make("UICorner", stepper, { CornerRadius = UDim.new(0, 5) })
		local minus = Controls.button(root, stepper, "smaller", px(0, 0), 34)
		local plus = Controls.button(root, stepper, "larger", px(86, 0), 34)
		local value = UI.text(stepper, "Value", "", px(34, 0), px(52, 34))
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
	local ui = control("uiSize", 47, 14, 21, function()
		return sizes.ui
	end, function(n)
		sizes.ui = n
	end)
	local code = control("codeSize", 89, 11, 24, function()
		return sizes.code
	end, function(n)
		sizes.code = n
	end)
	function refresh()
		ui()
		code()
		mark(sizes.build)
		local find, replace = history.counts()
		enabled(clear, find + replace > 0)
		status.Text = Language.text(if clear.Interactable then "historyLifetime" else "noHistory")
	end
	local choose = historyDialog(shield, history, function()
		refresh()
		layout()
		panel.Visible = true
	end)
	clear.Activated:Connect(function()
		panel.Visible = false
		choose()
	end)
	switch.Activated:Connect(function()
		sizes.build = not sizes.build
		update()
	end)
	local reset = Controls.button(root, panel, "resetSizes", px(436, 13), 28)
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
