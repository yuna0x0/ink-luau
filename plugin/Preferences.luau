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
type Sizes = { ui: number, code: number }
local Preferences = {}

function Preferences.read(settings: Plugin): Sizes
	local ok, stored = pcall(settings.GetSetting, settings, key)
	local function read(id: string, default: number, min: number, max: number): number
		local n = if ok and type(stored) == "table" then stored[id] else nil
		return if type(n) == "number" and n == n
			then math.clamp(math.round(n), min, max)
			else default
	end
	return { ui = read("ui", 16, 14, 21), code = read("code", 14, 11, 24) }
end

function Preferences.mount(
	root: Frame,
	gear: TextButton,
	settings: Plugin,
	sizes: Sizes,
	apply: () -> ()
)
	local shield, panel = Controls.dialog(root, "Settings", Language.text("settings"), 490, true)
	local msg = UI.text(panel, "Error", "", UDim2.new(), UDim2.new(), "error", nil, 15)
	local function layout()
		local bottom = if msg.Text == "" then 151 else Controls.wrap(msg, 18, 161, 454)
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
				actual and actual.ui == sizes.ui and actual.code == sizes.code,
				"Could not verify size settings"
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
	end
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
