--!strict

if not game:GetService("RunService"):IsEdit() then
	return
end

local toolbar = plugin:CreateToolbar("ink")
local button = toolbar:CreateButton("InkEditor", "Open the ink story editor", "", "ink")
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
local function sync()
	button:SetActive(widget.Enabled)
end
widget:GetPropertyChangedSignal("Enabled"):Connect(sync)
sync()
plugin.Unloading:Connect(function()
	dispose()
	widget:Destroy()
end)
