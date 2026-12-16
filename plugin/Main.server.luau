--!strict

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
local dispose = mount(widget, require(script.Parent.ink))
button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)
-- Studio lets the user assign a shortcut to this.
local action = plugin:CreatePluginAction(
	"InkOpen",
	Language.text("openAction"),
	Language.text("openHint"),
	icon(),
	true
)
action.Triggered:Connect(function()
	widget.Enabled = true
end)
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
