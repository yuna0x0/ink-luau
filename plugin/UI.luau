--!strict

local UI = {}
local function rgb(hex: string): Color3
	return Color3.fromHex(hex)
end
UI.color = {
	canvas = rgb("181B22"),
	panel = rgb("20242D"),
	strip = rgb("252A35"),
	line = rgb("343A48"),
	text = rgb("ECEDF2"),
	muted = rgb("A4AFC3"),
	dim = rgb("79869C"),
	active = rgb("FFB78F"),
	ink = rgb("352018"),
	success = rgb("77DDCA"),
	error = rgb("FF989C"),
	problem = rgb("472933"),
	selected = rgb("343B49"),
	action = rgb("42322E"),
}
local c = UI.color

function UI.make(kind: string, parent: Instance, props: { [string]: any }): any
	local object: any = Instance.new(kind)
	if object:IsA("GuiObject") then
		object.BackgroundTransparency = 1
		object.BorderSizePixel = 0
	end
	for k, v in props do
		object[k] = v
	end
	object.Parent = parent
	return object
end

function UI.frame(parent: Instance, name: string, pos: UDim2, size: UDim2, color: Color3): Frame
	return UI.make("Frame", parent, {
		Name = name,
		Position = pos,
		Size = size,
		BackgroundTransparency = 0,
		BackgroundColor3 = color,
	})
end

function UI.text(
	parent: Instance,
	name: string,
	caption: string,
	pos: UDim2,
	size: UDim2,
	color: Color3?,
	font: Enum.Font?,
	height: number?
): TextLabel
	return UI.make("TextLabel", parent, {
		Name = name,
		Text = caption,
		Position = pos,
		Size = size,
		TextColor3 = color or c.text,
		TextSize = height or 14,
		Font = font or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end

function UI.button(
	parent: Instance,
	name: string,
	caption: string,
	pos: UDim2,
	size: UDim2,
	style: string?
): TextButton
	local primary = style == "primary"
	local choice = style == "choice"
	local normal = if primary then c.active elseif choice then c.action else c.strip
	local button = UI.make("TextButton", parent, {
		Name = name,
		Text = caption,
		Position = pos,
		Size = size,
		TextSize = if choice then 15 else 13,
		Font = Enum.Font.GothamMedium,
		AutoButtonColor = false,
		TextWrapped = choice,
		BackgroundColor3 = normal,
		BackgroundTransparency = if style == "flat" then 1 else 0,
		TextColor3 = if primary then c.ink elseif choice then c.active else c.text,
	})
	UI.make("UICorner", button, { CornerRadius = UDim.new(0, 5) })
	button.MouseEnter:Connect(function()
		button.BackgroundTransparency = 0
		button.BackgroundColor3 = normal:Lerp(Color3.new(1, 1, 1), 0.09)
	end)
	button.MouseLeave:Connect(function()
		button.BackgroundTransparency = if style == "flat" then 1 else 0
		button.BackgroundColor3 = normal
	end)
	return button
end

function UI.scroll(parent: Instance, name: string, pos: UDim2, size: UDim2): ScrollingFrame
	return UI.make("ScrollingFrame", parent, {
		Name = name,
		Position = pos,
		Size = size,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = c.dim,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
	})
end

function UI.clear(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

return UI
