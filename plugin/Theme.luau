--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Palette = require(script.Parent.core.Palette)

local guide = Enum.StudioStyleGuideColor
local modifier = Enum.StudioStyleGuideModifier
local studio = settings().Studio

-- Surfaces and controls follow Studio. Text colors that Studio does not
-- provide in both themes come from the palette.
local roles: { [string]: { any } } = {
	canvas = { guide.ScriptBackground },
	currentLine = { guide.ScriptEditorCurrentLine },
	panel = { guide.MainBackground },
	footer = { guide.StatusBar },
	line = { guide.InputFieldBorder, modifier.Disabled },
	text = { guide.BrightText },
	accent = { guide.InfoText },
	button = { guide.Light },
	buttonHover = { guide.ScrollBar, modifier.Pressed },
	primary = { guide.DialogMainButton },
	primaryHover = { guide.DialogMainButton, modifier.Selected },
	primaryText = { guide.DialogMainButtonText },
}

local Theme = { dark = true, syntax = Palette.dark.syntax }

function Theme.refresh()
	local background = studio.Theme:GetColor(guide.MainBackground)
	Theme.dark = background.R * 0.299 + background.G * 0.587 + background.B * 0.114 < 0.5
	Theme.syntax = (if Theme.dark then Palette.dark else Palette.light).syntax
end

function Theme.color(role: string): Color3
	local entry = roles[role]
	if entry then
		return studio.Theme:GetColor(entry[1], entry[2] or modifier.Default)
	end
	local palette: any = if Theme.dark then Palette.dark else Palette.light
	return Color3.fromHex(palette[role])
end

function Theme.changed(callback: () -> ()): RBXScriptConnection
	return studio.ThemeChanged:Connect(function()
		Theme.refresh()
		callback()
	end)
end

Theme.refresh()

return Theme
