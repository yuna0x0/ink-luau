--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Cloned into one tester's PlayerGui only after the server grants access.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsClient() then
	return
end

local gui = script.Parent :: Instance
if not gui:IsA("ScreenGui") then
	return
end
local channel = gui:WaitForChild("Variables") :: RemoteEvent
local textService = game:GetService("TextService")
local px = UDim2.fromOffset
local text = Color3.fromHex("F5F5F7")
local muted = Color3.fromHex("B9BCC5")
local rule = Color3.fromHex("393B43")
local focus = Color3.fromHex("88AEFF")
local inset = 16
local function t(key: string): string
	return script:GetAttribute(key) :: string
end

local function border(item: GuiObject, radius: number, color: Color3): UIStroke
	Instance.new("UICorner", item).CornerRadius = UDim.new(0, radius)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Parent = item
	return stroke
end

local function box(parent: Instance, name: string, size: UDim2): Frame
	local item = Instance.new("Frame")
	item.Name = name
	item.Size = size
	item.BackgroundTransparency = 1
	item.BorderSizePixel = 0
	item.Parent = parent
	return item
end

local function label(parent: Instance, name: string, caption: string, size: number): TextLabel
	local item = Instance.new("TextLabel")
	item.Name = name
	item.Font = Enum.Font.BuilderSansMedium
	item.TextSize = size
	item.TextColor3 = text
	item.Text = caption
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.BackgroundTransparency = 1
	item.Size = UDim2.new()
	item.AutomaticSize = Enum.AutomaticSize.XY
	item.Parent = parent
	return item
end

local function divider(parent: Instance, name: string)
	local line = box(parent, name, UDim2.new(1, -2 * inset, 0, 1))
	line.Position = px(inset, 0)
	line.BackgroundColor3 = rule
	line.BackgroundTransparency = if name == "Divider" then 0.5 else 0
end

local frame = box(gui, "Inspector", UDim2.new())
frame.BackgroundColor3 = Color3.fromHex("1C1D22")
frame.BackgroundTransparency = 0
frame.AnchorPoint = Vector2.new(1, 0)
frame.Position = UDim2.new(1, -12, 0, 12)
border(frame, 10, Color3.fromHex("464850"))

local header = box(frame, "Header", UDim2.new())
header.Active = true
local toggle = Instance.new("TextButton")
toggle.Name = "Expand"
toggle.Text = ""
toggle.BackgroundColor3 = frame.BackgroundColor3
toggle.BorderSizePixel = 0
toggle.AnchorPoint = Vector2.new(1, 0)
toggle.Position = UDim2.fromScale(1, 0)
toggle.Parent = frame
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 10)
local title = label(header, "Title", t("debugState"), 18)
title.Font = Enum.Font.BuilderSansBold
title.AnchorPoint = Vector2.new(0, 0.5)
title.Position = UDim2.new(0, inset, 0.5, 0)
local mode = label(header, "Mode", t("debugReadOnly"), 14)
mode.TextColor3 = muted
mode.AnchorPoint = Vector2.new(1, 0.5)
mode.Position = UDim2.new(1, 0, 0.5, 0)
local arrow = box(toggle, "Chevron", px(16, 16))
arrow.AnchorPoint = Vector2.new(0.5, 0.5)
arrow.Position = UDim2.new(1, -23, 0.5, 0)
for _, side in { -1, 1 } do
	local arm = box(arrow, "Arm", px(9, 2))
	arm.AnchorPoint = Vector2.new(0.5, 0.5)
	arm.Position = px(8 + 3 * side, 8)
	arm.Rotation = -45 * side
	arm.BackgroundColor3 = muted
	arm.BackgroundTransparency = 0
end

local content = box(frame, "State", UDim2.new())
divider(content, "Top")
local storyId = label(content, "StoryId", "", 15)
storyId.Font = Enum.Font.RobotoMono
storyId.TextColor3 = muted
storyId.TextWrapped = true
storyId.Position = px(inset, 8)
storyId.Size = UDim2.new(1, -2 * inset, 0, 0)
storyId.AutomaticSize = Enum.AutomaticSize.Y
storyId.Visible = false
local list = Instance.new("ScrollingFrame")
list.Name = "Variables"
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = muted
list.ScrollingDirection = Enum.ScrollingDirection.Y
list.Position = px(0, 1)
list.Parent = content
local rows = Instance.new("UIListLayout")
rows.SortOrder = Enum.SortOrder.LayoutOrder
rows.Parent = list
local empty = label(list, "Empty", t("debugNoVars"), 16)
empty.TextColor3 = muted
empty.Size = UDim2.new(1, -2 * inset, 0, 50)
empty.AutomaticSize = Enum.AutomaticSize.Y
empty.TextWrapped = true
Instance.new("UIPadding", empty).PaddingLeft = UDim.new(0, inset)

local footer = box(content, "Footer", UDim2.new())
divider(footer, "Bottom")
local stats = box(footer, "Stats", UDim2.new(1, -2 * inset, 1, 0))
stats.Position = px(inset, 0)
local counters = Instance.new("UIListLayout")
counters.FillDirection = Enum.FillDirection.Horizontal
counters.VerticalAlignment = Enum.VerticalAlignment.Center
counters.SortOrder = Enum.SortOrder.LayoutOrder
counters.Padding = UDim.new(0, 8)
counters.Parent = stats
local function counter(key: string, order: number): TextLabel
	local caption = label(stats, key, t(key), 15)
	caption.LayoutOrder = order
	caption.TextColor3 = muted
	local value = label(stats, key .. "Value", "0", 15)
	value.LayoutOrder = order + 1
	value.Font = Enum.Font.BuilderSansBold
	return value
end
local turnValue = counter("turn", 1)
box(stats, "Gap", px(8, 1)).LayoutOrder = 3
local choiceValue = counter("choiceCount", 4)
local hint = label(footer, "Hint", "", 15)
hint.Position = UDim2.new(0, inset, 0.5, 0)
hint.AnchorPoint = Vector2.new(0, 0.5)
hint.TextWrapped = true
hint.Size = UDim2.new(1, -2 * inset, 0, 0)
hint.AutomaticSize = Enum.AutomaticSize.Y
hint.Visible = false

-- Keep the header in reach. Only a drag changes the tester's preferred position.
local corner: Vector2? = nil
local function place()
	local screen = gui.AbsoluteSize
	local width = frame.Size.X.Offset
	local height = frame.Size.Y.Offset
	local target = corner or Vector2.new(screen.X - 12, 12)
	frame.Position = px(
		math.clamp(target.X, width + 12, math.max(width + 12, screen.X - 12)),
		math.clamp(target.Y, 12, math.max(12, screen.Y - height - 12))
	)
end
local drag = Instance.new("UIDragDetector")
drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
drag.Parent = header
local grab = Vector2.zero
drag.DragStart:Connect(function(point)
	grab = point - Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
end)
drag.DragContinue:Connect(function(point)
	corner = point - grab
	place()
end)

local readOnly = false
local function layout()
	local open = content.Visible
	local width = math.max(
		1,
		math.min(gui.AbsoluteSize.X - 24, if open then 360 else title.AbsoluteSize.X + 64)
	)
	local head = math.max(44, title.AbsoluteSize.Y + 20)
	mode.Visible = open and readOnly
	if mode.Visible and title.AbsoluteSize.X + mode.AbsoluteSize.X + 76 > width then
		head += mode.AbsoluteSize.Y + 4
		title.Position = px(inset, 10 + title.AbsoluteSize.Y / 2)
		mode.AnchorPoint = Vector2.new(0, 1)
		mode.Position = UDim2.new(0, inset, 1, -10)
	else
		title.Position = UDim2.new(0, inset, 0.5, 0)
		mode.AnchorPoint = Vector2.new(1, 0.5)
		mode.Position = UDim2.new(1, 0, 0.5, 0)
	end
	local foot = math.max(
		38,
		(if hint.Visible then hint.AbsoluteSize.Y else counters.AbsoluteContentSize.Y) + 16
	)
	local height = rows.AbsoluteContentSize.Y
	local top = if storyId.Visible then storyId.AbsoluteSize.Y + 12 else 1
	local cap = math.clamp(math.floor(gui.AbsoluteSize.Y * 0.5) - head - foot - top - 11, 50, 260)
	local body = math.clamp(height, 50, cap)
	frame.Size = px(width, head + (if open then top + body + foot else 0))
	place()
	header.Size = UDim2.new(1, -44, 0, head)
	toggle.Size = px(44, head)
	arrow.Rotation = if open then 180 else 0
	content.Position = px(0, head)
	content.Size = UDim2.new(1, 0, 0, top + body + foot)
	list.Position = px(0, top)
	list.Size = UDim2.new(1, 0, 0, body)
	list.CanvasSize = px(0, height)
	footer.Position = px(0, top + body)
	footer.Size = UDim2.new(1, 0, 0, foot)
end

local function feedback(key: string?)
	hint.TextColor3 = if key == "debugRejected" then Color3.fromHex("FFB6AA") else muted
	hint.Text = if key then t(key) else ""
	hint.Visible = key ~= nil
	stats.Visible = not hint.Visible
	layout()
end

toggle.Activated:Connect(function()
	content.Visible = not content.Visible
	feedback(nil)
end)
for _, item in { gui, title, mode, hint, storyId } do
	item:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
end
rows:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(layout)
counters:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(layout)

local serial = 0
local entries: { [string]: { row: Frame, value: any, writable: boolean, resize: () -> () } } = {}
local function addRow(name: string, value: any, writable: boolean, index: number)
	local existing = entries[name]
	if existing then
		if
			existing.value == value
			and existing.writable == writable
			and existing.row.LayoutOrder == index
		then
			return
		end
		existing.row:Destroy()
	end
	local row = box(list, name, UDim2.new(1, 0, 0, 50))
	row.LayoutOrder = index
	if index > 1 then
		divider(row, "Divider")
	end
	local original = tostring(value)
	local key = label(row, "Key", name, 15)
	key.Font = Enum.Font.RobotoMono
	key.TextColor3 = muted
	key.TextWrapped = true
	key.Position = px(inset, 8)
	key.AutomaticSize = Enum.AutomaticSize.None
	local field: TextLabel | TextBox | TextButton
	if not writable then
		field = label(row, "Value", original, 16)
	elseif type(value) == "boolean" then
		local button = Instance.new("TextButton")
		field = button
		button.Activated:Connect(function()
			if entries[name] and entries[name].row == row then
				channel:FireServer(serial, name, not value)
			end
		end)
	else
		local input = Instance.new("TextBox")
		field = input
		input.ClearTextOnFocus = false
		local revision = serial
		input.Focused:Connect(function()
			revision = serial
			feedback("debugHint")
		end)
		input.FocusLost:Connect(function(enter: boolean)
			if not entries[name] or entries[name].row ~= row then
				return
			end
			local raw = input.Text
			input.Text = original
			feedback(nil)
			if not enter or raw == original then
				return
			end
			if serial ~= revision then
				feedback("debugRejected")
				return
			end
			if type(value) == "number" then
				local n = tonumber(raw)
				if not n then
					feedback("debugRejected")
					return
				end
				channel:FireServer(revision, name, n)
			else
				channel:FireServer(revision, name, raw)
			end
		end)
	end
	if writable then
		field.Name = "Value"
		field.Font = Enum.Font.BuilderSansMedium
		field.TextSize = 16
		field.Text = original
		field.TextColor3 = text
		field.TextXAlignment = Enum.TextXAlignment.Left
		field.BackgroundColor3 = Color3.fromHex("2B2D35")
		field.BorderSizePixel = 0
		local pad = Instance.new("UIPadding", field)
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
		local outline = border(field, 5, Color3.fromHex("4B4E59"))
		if field:IsA("TextBox") then
			field.Focused:Connect(function()
				outline.Color = focus
			end)
			field.FocusLost:Connect(function()
				outline.Color = Color3.fromHex("4B4E59")
			end)
		end
	end
	field.TextWrapped = true
	field.AutomaticSize = Enum.AutomaticSize.None
	field.Parent = row
	local function resize()
		local width = list.AbsoluteSize.X
		if width < 100 or not content.Visible then
			return
		end
		local function measure(item: TextLabel | TextBox | TextButton, w: number)
			return textService:GetTextSize(
				item.Text,
				item.TextSize,
				item.Font,
				Vector2.new(math.floor(w) - 2, 100000)
			).Y
		end
		local padding = if writable then 20 else 0
		local keyHeight = measure(key, width * 0.4 - inset - 12)
		if keyHeight > measure(key, 100000) then
			local span = width - inset * 2
			local labelHeight = measure(key, span) + 2
			local valueHeight = measure(field, span - padding)
			local h = if writable then math.max(34, valueHeight + 14) else valueHeight + 2
			key.Size = px(span, labelHeight)
			field.Position = px(inset, labelHeight + 14)
			field.Size = px(span, h)
			row.Size = UDim2.new(1, 0, 0, labelHeight + h + 22)
			return
		end
		local valueHeight = measure(field, width * 0.6 - inset - padding)
		local h = math.max(34, keyHeight + 2, valueHeight + (if writable then 14 else 2))
		key.Size = UDim2.new(0.4, -inset - 12, 0, h)
		field.Position = UDim2.new(0.4, 0, 0, 8)
		field.Size = UDim2.new(0.6, -inset, 0, h)
		row.Size = UDim2.new(1, 0, 0, h + 16)
	end
	entries[name] = { row = row, value = value, writable = writable, resize = resize }
	field:GetPropertyChangedSignal("Text"):Connect(resize)
	resize()
end

local function resizeRows()
	for _, entry in entries do
		entry.resize()
	end
end
local lastWidth = 0
list:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if list.AbsoluteSize.X ~= lastWidth then
		lastWidth = list.AbsoluteSize.X
		resizeRows()
	end
end)
content:GetPropertyChangedSignal("Visible"):Connect(resizeRows)
local preferred =
	game:GetService("GuiService"):GetPropertyChangedSignal("PreferredTextSize"):Connect(resizeRows)
gui.Destroying:Once(function()
	preferred:Disconnect()
end)

local function display(
	revision: number,
	turn: number,
	choices: number,
	values: { [string]: any },
	writable: { [string]: boolean },
	edit: boolean,
	rejected: boolean,
	id: string?
)
	serial = revision
	if storyId.Text ~= (id or "") then
		storyId.Text = id or ""
		storyId.Visible = id ~= nil
		list.CanvasPosition = Vector2.zero
		for key, item in entries do
			entries[key] = nil
			item.row:Destroy()
		end
	end
	local names = {}
	readOnly = true
	for name in values do
		table.insert(names, name)
		if edit and writable[name] then
			readOnly = false
		end
	end
	table.sort(names)
	turnValue.Text, choiceValue.Text = tostring(turn), tostring(choices)
	empty.Visible = #names == 0
	for name, entry in entries do
		if values[name] == nil then
			entries[name] = nil
			entry.row:Destroy()
		end
	end
	for index, name in names do
		addRow(name, values[name], edit and writable[name], index)
	end
	feedback(if rejected then "debugRejected" else nil)
end
content.Visible = false
layout()
channel.OnClientEvent:Connect(display)
channel:FireServer()
