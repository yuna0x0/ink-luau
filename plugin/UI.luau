--!strict

local Theme = require(script.Parent.Theme)

local UI = {}

-- Colors are passed as Theme role names. The role is kept as an attribute on
-- the object, so that a theme change can recolor everything in place.
function UI.paint(object: Instance, property: string, role: string)
	if object:GetAttribute(property) ~= role then
		object:SetAttribute(property, role);
		(object :: any)[property] = Theme.color(role)
	end
end

function UI.recolor(root: Instance)
	for _, object in root:GetDescendants() do
		for property, role in object:GetAttributes() do
			(object :: any)[property] = Theme.color(role :: any)
		end
	end
end

function UI.make(kind: string, parent: Instance, props: { [string]: any }): any
	local object: any = Instance.new(kind)
	if object:IsA("GuiObject") then
		object.BackgroundTransparency = 1
		object.BorderSizePixel = 0
	end
	for k, v in props do
		if type(v) == "string" and string.find(k, "Color") then
			UI.paint(object, k, v)
		else
			object[k] = v
		end
	end
	object.Parent = parent
	return object
end

function UI.frame(parent: Instance, name: string, pos: UDim2, size: UDim2, color: string): Frame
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
	color: string?,
	font: Enum.Font?,
	height: number?
): TextLabel
	return UI.make("TextLabel", parent, {
		Name = name,
		Text = caption,
		Position = pos,
		Size = size,
		TextColor3 = color or "text",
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
	local choice = style == "choice"
	-- The main button, or one for an action that loses something
	local strong = if style == "primary" or style == "danger" then style else nil
	local normal = strong or "button"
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
		TextColor3 = if strong then strong .. "Text" elseif choice then "accent" else "text",
	})
	UI.make("UICorner", button, { CornerRadius = UDim.new(0, 5) })
	button.MouseEnter:Connect(function()
		button.BackgroundTransparency = 0
		UI.paint(button, "BackgroundColor3", normal .. "Hover")
	end)
	button.MouseLeave:Connect(function()
		button.BackgroundTransparency = if style == "flat" then 1 else 0
		UI.paint(button, "BackgroundColor3", normal)
	end)
	return button
end

-- Controls side by side. With `UI.fill`, one takes the space that is left.
function UI.row(parent: Instance, name: string, pos: UDim2, size: UDim2): Frame
	local row = UI.make("Frame", parent, { Name = name, Position = pos, Size = size })
	UI.make("UIListLayout", row, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	})
	return row
end

function UI.fill(object: GuiObject)
	UI.make("UIFlexItem", object, { FlexMode = Enum.UIFlexMode.Fill })
end

-- A button as wide as its text, which depends on the language
function UI.fit(
	parent: Instance,
	name: string,
	caption: string,
	height: number,
	style: string?
): TextButton
	local button = UI.button(parent, name, caption, UDim2.new(), UDim2.fromOffset(0, height), style)
	button.AutomaticSize = Enum.AutomaticSize.X
	UI.make("UIPadding", button, { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
	return button
end

function UI.scroll(parent: Instance, name: string, pos: UDim2, size: UDim2): ScrollingFrame
	return UI.make("ScrollingFrame", parent, {
		Name = name,
		Position = pos,
		Size = size,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = "dim",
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
