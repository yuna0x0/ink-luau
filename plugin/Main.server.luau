--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

if not game:GetService("RunService"):IsEdit() then
	return
end

local Language = require(script.Parent.core.Language)
local Theme = require(script.Parent.Theme)

Language.use(game:GetService("StudioService").StudioLocaleId)

-- Uploaded copies of the square logo without its background. The ribbon does
-- not draw an EditableImage (Studio 0.751), so it cannot use Logo.luau.
local function icon(): string
	return if Theme.dark then "rbxassetid://120091394388067" else "rbxassetid://109737400525900"
end

local toolbar = plugin:CreateToolbar("ink")
local button = toolbar:CreateButton("InkEditor", Language.text("openTooltip"), icon(), "ink")
button.ClickableWhenViewportHidden = true
local widget = plugin:CreateDockWidgetPluginGuiAsync(
	"InkStoryEditor",
	DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Float, false, false, 940, 580, 640, 360)
)
widget.Title = "ink"
widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local mount = require(script.Parent.Studio)
local dispose, command, activate = mount(widget, require(script.Parent.InkRoblox.ink), plugin)
button.Click:Connect(function()
	if widget.Enabled then
		widget.Enabled = false
	else
		activate()
	end
end)
-- Studio lets the user assign a shortcut to this.
local action = plugin:CreatePluginAction(
	"InkOpen",
	Language.text("openAction"),
	Language.text("openHint"),
	icon(),
	true
)
action.Triggered:Connect(activate)
-- Studio can handle a shortcut before a focused source box receives it.
local function bindCommand(id: string, key: string)
	local title = "ink: " .. Language.text(key)
	local binding = plugin:CreatePluginAction(id, title, title, icon(), true)
	binding.Triggered:Connect(function()
		command(key)
	end)
end
bindCommand("InkOpenProject", "openProject")
bindCommand("InkSaveProject", "save")
bindCommand("InkSaveFile", "saveFile")
bindCommand("InkCloseTab", "closeTab")
bindCommand("InkFind", "find")
bindCommand("InkReplace", "replace")
bindCommand("InkFindInSelection", "findSelection")
bindCommand("InkNextMatch", "nextMatch")
bindCommand("InkPreviousMatch", "previousMatch")
local function sync()
	button:SetActive(widget.Enabled)
end
widget:GetPropertyChangedSignal("Enabled"):Connect(sync)
sync()
local theme = Theme.changed(function()
	button.Icon = icon()
end)
plugin.Unloading:Connect(function()
	theme:Disconnect()
	dispose()
	widget:Destroy()
end)
