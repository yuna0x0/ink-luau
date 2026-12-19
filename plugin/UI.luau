--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Theme = require(script.Parent.Theme)

local UI = {}
local interfaceSize = 16

-- Return the byte offset of the nearest grapheme boundary, including joined emoji.
function UI.nearest(line: string, x: number, width: (string) -> number): number
	if x <= 0 or line == "" then
		return 0
	end
	if x >= width(line) then
		return #line
	end
	local stops = { 0 }
	for _, last in utf8.graphemes(line) do
		table.insert(stops, last)
	end
	local lo, hi = 1, #stops
	while lo < hi do
		local mid = math.ceil((lo + hi) / 2)
		local left = width(string.sub(line, 1, stops[mid - 1]))
		local right = width(string.sub(line, 1, stops[mid]))
		if x >= (left + right) / 2 then
			lo = mid
		else
			hi = mid - 1
		end
	end
	return stops[lo]
end

function UI.fontSize(base: number): number
	return base + interfaceSize - 16
end

function UI.setSize(root: Frame, size: number)
	interfaceSize = size
	for _, obj in root:GetDescendants() do
		local base = obj:GetAttribute("InkSize")
		if type(base) == "number" then
			(obj :: any).TextSize = UI.fontSize(base)
		end
	end
end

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
			if type(role) == "string" and string.find(property, "Color") then
				(object :: any)[property] = Theme.color(role)
			end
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
		if k == "TextSize" and not props.CodeSize then
			object:SetAttribute("InkSize", v)
			object.TextSize = UI.fontSize(v)
		elseif k == "CodeSize" then
			continue
		elseif type(v) == "string" and string.find(k, "Color") then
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
	height: number?,
	codeSize: boolean?
): TextLabel
	return UI.make("TextLabel", parent, {
		Name = name,
		Text = caption,
		Position = pos,
		Size = size,
		TextColor3 = color or "text",
		TextSize = height or 16,
		CodeSize = codeSize,
		Font = font or Enum.Font.BuilderSans,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end

-- Studio also sends hover events to controls behind pop-ups. Only refresh
-- controls under the pointer when a menu or dialog opens or closes.
local layer: GuiObject? = nil
local underPointer: { [() -> ()]: boolean } = {}

function UI.overlay(panel: GuiObject)
	local function update()
		if panel.Visible and panel.Parent then
			layer = panel
		elseif layer == panel then
			layer = nil
		else
			return
		end
		for refresh in underPointer do
			refresh()
		end
	end
	panel:GetPropertyChangedSignal("Visible"):Connect(update)
	panel.Destroying:Connect(function()
		if layer == panel then
			layer = nil
		end
	end)
end

function UI.hover(object: GuiObject, change: (boolean) -> ())
	local active = false
	local function refresh()
		local front = layer
		local over = object.GuiState == Enum.GuiState.Hover
			or object.GuiState == Enum.GuiState.Press
		underPointer[refresh] = if over then true else nil
		local visible = over and (not front or object:IsDescendantOf(front))
		if active ~= visible then
			active = visible
			change(visible)
		end
	end
	object:GetPropertyChangedSignal("GuiState"):Connect(refresh)
	object.Destroying:Connect(function()
		underPointer[refresh] = nil
	end)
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
		TextSize = if choice then 17 else 16,
		Font = Enum.Font.BuilderSansMedium,
		AutoButtonColor = false,
		TextWrapped = choice,
		BackgroundColor3 = normal,
		BackgroundTransparency = if style == "flat" or style == "row" then 1 else 0,
		TextColor3 = if strong then strong .. "Text" elseif choice then "accent" else "text",
	})
	if style == "row" then
		return button
	end
	if style ~= "flat" then
		UI.make("UICorner", button, { CornerRadius = UDim.new(0, 5) })
	end
	local hovered = false
	local function paint()
		local clear = style == "flat" and not hovered and not button.Selected
		button.BackgroundTransparency = if clear then 1 else 0
		UI.paint(button, "BackgroundColor3", if hovered then normal .. "Hover" else normal)
	end
	UI.hover(button, function(over)
		hovered = over
		paint()
	end)
	if style == "flat" then
		button:GetPropertyChangedSignal("Selected"):Connect(paint)
	end
	return button
end

-- Controls side by side. With `UI.fill`, one takes the space that is left.
function UI.row(parent: Instance, name: string, pos: UDim2, size: UDim2, gap: number?): Frame
	local row = UI.make("Frame", parent, { Name = name, Position = pos, Size = size })
	UI.make("UIListLayout", row, {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap or 6),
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
