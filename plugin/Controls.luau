--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local UI = require(script.Parent.UI)
local Stories = require(script.Parent.InkRoblox.Stories)
local Language = require(script.Parent.core.Language)
local px = UDim2.fromOffset

local masks = require(script.Parent.core.IconData)
local paths = masks.icons
local images: { [string]: Content | boolean } = {}
local Controls = {}

local function imageFor(key: string): Content?
	local cached = images[key]
	if cached ~= nil then
		return if typeof(cached) == "Content" then cached else nil
	end
	local ok, result = pcall(function()
		local side = masks.size
		local size = Vector2.one * side
		local pixels = buffer.create(side * side * 4)
		local offset = 0
		for count, alpha in string.gmatch(paths[key], "(%x%x)(%x%x)") do
			local rgba = 0xFFFFFF + (tonumber(alpha, 16) :: number) * 0x1000000
			for _ = 1, tonumber(count, 16) :: number do
				buffer.writeu32(pixels, offset, rgba)
				offset += 4
			end
		end
		assert(offset == buffer.len(pixels), "Incomplete icon mask")
		local image = game:GetService("AssetService"):CreateEditableImage({ Size = size })
		image:WritePixelsBuffer(Vector2.zero, size, pixels)
		return Content.fromObject(image)
	end)
	images[key] = if ok then result else false
	return if ok then result else nil
end

-- Render the bundled Lucide mask without requiring a published asset.
function Controls.icon(parent: GuiObject, key: string, role: string)
	local icon = UI.make("Frame", parent, {
		Name = "Icon",
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = px(18, 18),
	})
	local content = imageFor(key)
	if content then
		UI.make("ImageLabel", icon, {
			Name = "Glyph",
			Size = UDim2.fromScale(1, 1),
			ImageContent = content,
			ImageColor3 = role,
		})
		return
	end
	-- If EditableImage is unavailable, render the same mask in horizontal runs.
	local index, width = 0, 0
	for count, alpha in string.gmatch(paths[key], "(%x%x)(%x%x)") do
		for _ = 1, tonumber(count, 16) :: number do
			local x, y = index % masks.size, math.floor(index / masks.size)
			if (tonumber(alpha, 16) :: number) >= 110 then
				width += 1
			elseif width > 0 then
				UI.frame(icon, "Run", px((x - width) / 2, y / 2), px(width / 2, 0.5), role)
				width = 0
			end
			index += 1
		end
	end
end

-- Repaint the icon of a button, for a control that shows an on and off state.
function Controls.tint(button: GuiObject, role: string)
	local icon = button:FindFirstChild("Icon")
	if not icon then
		return
	end
	for _, part in icon:GetChildren() do
		if part:IsA("ImageLabel") then
			UI.paint(part, "ImageColor3", role)
		elseif part:IsA("Frame") then
			UI.paint(part, "BackgroundColor3", role)
		end
	end
end

local function tooltip(button: GuiObject, show: () -> TextLabel?)
	local tip: TextLabel? = nil
	local pending: thread? = nil
	local function hide()
		if pending then
			task.cancel(pending)
			pending = nil
		end
		if tip then
			tip:Destroy()
			tip = nil
		end
	end
	button.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then
			hide()
		end
	end)
	button.Destroying:Connect(hide)
	UI.hover(button, function(over)
		hide()
		if over then
			pending = task.delay(0.45, function()
				pending = nil
				if button.Parent and button.GuiState == Enum.GuiState.Hover then
					tip = show()
				end
			end)
		end
	end)
end

-- A labeled icon with a tooltip confined to the widget.
function Controls.button(
	root: Frame,
	parent: Instance,
	key: string,
	pos: UDim2,
	size: number,
	role: string?,
	caption: string?
): TextButton
	local button = UI.button(parent, key, "", pos, px(size, size), "flat")
	Controls.icon(button, key, role or "muted")
	button:GetPropertyChangedSignal("Interactable"):Connect(function()
		local icon = button:FindFirstChild("Icon")
		if icon then
			local fade = if button.Interactable then 0 else 0.6
			for _, part in icon:GetChildren() do
				if part:IsA("ImageLabel") then
					part.ImageTransparency = fade
				elseif part:IsA("Frame") then
					part.BackgroundTransparency = fade
				end
			end
		end
	end)
	Controls.hint(root, button, caption or Language.text(key))
	return button
end

-- Share tooltip placement between icon buttons and compact text controls.
function Controls.hint(root: Frame, button: GuiObject, caption: string)
	tooltip(button, function()
		local label = UI.text(root, "Tooltip", caption, px(0, 0), px(0, 28), "text", nil, 15)
		local xy = button.AbsolutePosition - root.AbsolutePosition
		label.AutomaticSize = Enum.AutomaticSize.X
		label.TextTruncate = Enum.TextTruncate.None
		label.BackgroundTransparency = 0
		UI.paint(label, "BackgroundColor3", "button")
		UI.make("UICorner", label, { CornerRadius = UDim.new(0, 4) })
		UI.make("UIPadding", label, { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) })
		local right = xy.X > root.AbsoluteSize.X / 2
		label.AnchorPoint = Vector2.new(if right then 1 else 0, 0)
		label.Position = px(
			xy.X + (if right then button.AbsoluteSize.X else 0),
			if xy.Y + button.AbsoluteSize.Y + 36 > root.AbsoluteSize.Y
				then xy.Y - 32
				else xy.Y + button.AbsoluteSize.Y + 4
		)
		label.ZIndex = 24
		return label
	end)
end

-- Reveal a clipped name without changing the width or position of a tab.
function Controls.truncated(root: Frame, button: GuiObject, label: TextLabel | TextButton)
	tooltip(button, function()
		if label.TextFits then
			return nil
		end
		local width = math.min(
			root.AbsoluteSize.X - 20,
			game:GetService("TextService"):GetTextSize(
				label.ContentText,
				UI.fontSize(16),
				Enum.Font.BuilderSans,
				Vector2.new(4000, 50)
			).X + 26
		)
		local at = button.AbsolutePosition - root.AbsolutePosition
		local below = at.Y + button.AbsoluteSize.Y + 3
		local above = below + 80 > root.AbsoluteSize.Y
		local text = UI.text(
			root,
			"Tooltip",
			label.Text,
			px(
				math.clamp(at.X, 8, root.AbsoluteSize.X - width - 8),
				if above then at.Y - 3 else below
			),
			px(width, 0)
		)
		text.RichText = label.RichText
		text.AnchorPoint = Vector2.new(0, if above then 1 else 0)
		text.TextTruncate = Enum.TextTruncate.None
		text.TextWrapped = true
		text.AutomaticSize = Enum.AutomaticSize.Y
		text.BackgroundTransparency = 0
		text.ZIndex = 24
		UI.paint(text, "BackgroundColor3", "button")
		UI.make("UIPadding", text, {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		})
		return text
	end)
end

-- A single-line field that retains its contents on focus.
function Controls.field(
	parent: Instance,
	key: string,
	pos: UDim2,
	size: UDim2,
	keepFocus: ((InputObject?) -> boolean)?
): TextBox
	local field: TextBox = UI.make("TextBox", parent, {
		Name = key,
		Position = pos,
		Size = size,
		BackgroundTransparency = 0,
		BackgroundColor3 = "canvas",
		TextColor3 = "text",
		PlaceholderColor3 = "dim",
		PlaceholderText = Language.text(key),
		Text = "",
		Font = Enum.Font.BuilderSans,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	})
	UI.make("UICorner", field, { CornerRadius = UDim.new(0, 4) })
	UI.make("UIPadding", field, { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) })
	local stroke = UI.make("UIStroke", field, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	UI.paint(stroke, "Color", "line")
	field.Focused:Connect(function()
		UI.paint(stroke, "Color", "accent")
	end)
	field.FocusLost:Connect(function(_, input)
		if not keepFocus or not keepFocus(input) then
			UI.paint(stroke, "Color", "line")
		end
	end)
	return field
end

-- A modal must consume clicks before they reach other buttons in Studio.
function Controls.shield(root: Frame, name: string): TextButton
	return UI.make("TextButton", root, {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = "canvas",
		Visible = false,
	})
end

-- Keep the dialog frame and title consistent. The caller lays out its
-- content and sets the height when it opens or a validation message changes.
function Controls.dialog(
	root: Frame,
	name: string,
	title: string,
	width: number,
	dismissible: boolean
)
	local shield = Controls.shield(root, name)
	shield.Active = true
	shield.BackgroundTransparency = 0.3
	shield.ZIndex = 20
	UI.overlay(shield)
	local panel = UI.frame(shield, "Panel", UDim2.fromScale(0.5, 0.5), px(width, 0), "panel")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	UI.make("UICorner", panel, { CornerRadius = UDim.new(0, 8) })
	local heading = UI.text(
		panel,
		"Title",
		title,
		px(18, 12),
		px(width - (if dismissible then 70 else 36), 30),
		"text",
		Enum.Font.BuilderSansBold,
		20
	)
	if dismissible then
		Controls.button(root, panel, "close", px(width - 42, 13), 28).Activated:Connect(function()
			shield.Visible = false
		end)
	end
	return shield, panel, heading
end

-- Use real ancestors so dots in project and package names stay intact.
function Controls.location(instance: Instance): string
	local parts = {}
	local node: Instance? = instance
	while node and node ~= game do
		table.insert(parts, 1, node.Name)
		node = node.Parent
	end
	return table.concat(parts, " > ")
end

-- Escape names before embedding them in a translated message.
function Controls.escape(value: string): string
	local literal = string.gsub(value, "&", "&amp;")
	literal = string.gsub(literal, "<", "&lt;")
	literal = string.gsub(literal, ">", "&gt;")
	return literal
end

-- Mark a filename or Explorer location inside a sentence.
function Controls.code(value: string): string
	return '<font face="RobotoMono">' .. Controls.escape(value) .. "</font>"
end

-- Only fixed messages contain these paths. Names, errors and story text stay literal.
function Controls.message(label: TextLabel | TextButton, message: string)
	local term: string?
	if message == Language.text("rootFolder") then
		term = "InkStoriesRoot"
	elseif message == Language.text("saveProject") then
		term = "ServerStorage.InkStories"
	elseif message == Language.text("renameHint") then
		term = "InkStories"
	elseif message == Language.text("restoreHint") then
		term = "ServerStorage"
	elseif message == Language.text("removePlatform") then
		term = "InkPlatform"
	elseif message == Language.text("customHint") then
		term = "InkCustom"
	elseif message == Language.text("editorUpdate") then
		term = "InkStudio.rbxm"
	end
	local start, stop
	if term then
		start, stop = string.find(message, term, 1, true)
	end
	label.RichText = start ~= nil
	if start and stop and term then
		local code = term
		if term == "ServerStorage.InkStories" or term == "InkStories" then
			local folder = Stories.root()
			local name = if folder then folder.Name else "InkStories"
			code = if term == "InkStories" then name else "ServerStorage > " .. name
		end
		label.Text = string.sub(message, 1, start - 1)
			.. Controls.code(code)
			.. string.sub(message, stop + 1)
	else
		label.Text = message
	end
end

-- Only fixed, translated command labels enter rich text.
function Controls.projectPath(command: string): string
	local path = Language.text("project") .. " &gt; " .. Language.text(command)
	return "<b>" .. string.gsub(path, " ", "\u{a0}") .. "</b>"
end

local function textHeight(label: TextLabel, width: number): number
	local service = game:GetService("TextService")
	if label.RichText then
		local params = Instance.new("GetTextBoundsParams")
		params.Text = label.Text
		params.RichText = true
		params.Font = label.FontFace
		params.Size = label.TextSize
		params.Width = width
		local ok, size = pcall(service.GetTextBoundsAsync, service, params)
		if ok then
			return size.Y
		end
	end
	return service:GetTextSize(
		if label.RichText then label.ContentText else label.Text,
		label.TextSize,
		if label.RichText then Enum.Font.BuilderSansBold else label.Font,
		Vector2.new(width, 4096)
	).Y
end

-- Hidden text takes no space. Use the selected UI size for translated lines.
function Controls.wrap(
	label: TextLabel,
	x: number,
	y: number,
	width: number,
	limit: number?
): number
	label.Visible = label.Text ~= ""
	if not label.Visible then
		return y
	end
	local height =
		math.min(math.max(label.TextSize, textHeight(label, width - 4)) + 4, limit or 4096)
	label.TextWrapped = true
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Position = px(x, y)
	label.Size = px(width, height)
	return y + height
end

-- A checked row chooses the entry point for both import and main-file deletion.
function Controls.entryList(
	root: Frame,
	list: ScrollingFrame,
	choices: { string },
	initial: string?,
	selectEntry: (string?) -> ()
)
	UI.clear(list)
	local function selectFile(name: string?)
		for _, button in list:GetChildren() do
			if button:IsA("TextButton") then
				local chosen = button.Text == name
				UI.paint(button, "TextColor3", if chosen then "accent" else "text")
				button.Selected = chosen
				local check = button:FindFirstChild("Check") :: Frame
				check.Visible = chosen
			end
		end
		selectEntry(name)
	end
	list.CanvasSize = px(0, #choices * 34)
	list.CanvasPosition = Vector2.zero
	for i, name in choices do
		local button =
			UI.button(list, "Entry", name, px(0, (i - 1) * 34), UDim2.new(1, -10, 0, 32), "flat")
		button.TextXAlignment = Enum.TextXAlignment.Left
		button.TextTruncate = Enum.TextTruncate.AtEnd
		UI.make(
			"UIPadding",
			button,
			{ PaddingLeft = UDim.new(0, 32), PaddingRight = UDim.new(0, 28) }
		)
		local book = UI.make("Frame", button, { Position = px(-26, 4), Size = px(20, 24) })
		Controls.icon(book, "book", "muted")
		local mark = UI.make(
			"Frame",
			button,
			{ Name = "Check", Position = UDim2.new(1, 0, 0, 4), Size = px(20, 24) }
		)
		Controls.icon(mark, "check", "accent")
		Controls.truncated(root, button, button)
		button.Activated:Connect(function()
			selectFile(name)
		end)
	end
	selectFile(initial)
end

export type Item = {
	key: string,
	action: () -> (),
	disabled: boolean?,
	section: boolean?,
	heading: string?,
	label: string?,
}
-- A shared pop-up for file and text commands. Outside clicks dismiss the menu.
function Controls.menu(root: GuiObject)
	local panel = UI.frame(root, "Context", px(0, 0), px(0, 0), "panel")
	panel.Visible = false
	panel.ZIndex = 16
	UI.overlay(panel)
	panel.Active = true
	UI.make("UICorner", panel, { CornerRadius = UDim.new(0, 6) })
	local border = UI.make("UIStroke", panel, {})
	UI.paint(border, "Color", "line")
	local scroll = UI.scroll(panel, "Commands", px(5, 4), UDim2.new(1, -10, 1, -8))
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	local function hide()
		panel.Visible = false
		-- Release labels and callbacks that can contain a previous search.
		UI.clear(scroll)
	end
	local escaped = 0
	local function dismiss(input: InputObject)
		if not panel.Visible then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape then
			escaped = os.clock()
			hide()
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local pt = Vector2.new(input.Position.X, input.Position.Y) - panel.AbsolutePosition
			if
				pt.X < 0
				or pt.Y < 0
				or pt.X > panel.AbsoluteSize.X
				or pt.Y > panel.AbsoluteSize.Y
			then
				hide()
			end
		end
	end
	-- Studio sends pointer events to the innermost active control.
	local function watch(obj: Instance)
		if obj:IsA("GuiObject") and obj.Active and not obj:IsDescendantOf(panel) then
			obj.InputBegan:Connect(dismiss)
		end
	end
	root.InputBegan:Connect(dismiss)
	for _, obj in root:GetDescendants() do
		watch(obj)
	end
	root.DescendantAdded:Connect(watch)
	local function show(at: Vector2, items: { Item }, preferredWidth: number?, anchor: GuiObject?)
		UI.clear(scroll)
		local bounds = root.AbsoluteSize
		local width =
			math.min((preferredWidth or 260) * math.max(1, UI.fontSize(16) / 16), bounds.X - 10)
		local total = #items * 34
		for _, item in items do
			if item.section then
				total += 9
				if item.heading then
					total += 28
				end
			end
		end
		local height = math.min(total + 8, bounds.Y - 10)
		local point = at - root.AbsolutePosition
		if anchor then
			-- Keep the active field visible while scrolling through its history.
			local edge = anchor.AbsolutePosition - root.AbsolutePosition
			point = Vector2.new(edge.X + anchor.AbsoluteSize.X - width, point.Y)
			local above = edge.Y - 7
			local below = bounds.Y - point.Y - 4
			height = math.min(height, 8 * 34 + 8 + 9, math.max(above, below))
			if height > below then
				point = Vector2.new(point.X, above + 4 - height)
			end
		end
		panel.Size = px(width, height)
		panel.Position = px(
			math.clamp(point.X, 4, math.max(4, bounds.X - width - 4)),
			math.clamp(point.Y, 4, math.max(4, bounds.Y - height - 4))
		)
		scroll.CanvasSize = px(0, total)
		scroll.CanvasPosition = Vector2.zero
		local y = 0
		local inset = 12
		local gap = if anchor and total + 8 > height then 4 else 0
		for _, item in items do
			if item.section then
				UI.frame(scroll, "Divider", px(6, y + 4), UDim2.new(1, -12 - gap, 0, 1), "line")
				y += 9
				if item.heading then
					UI.text(
						scroll,
						"ProjectName",
						item.heading,
						px(inset, y),
						UDim2.new(1, -24, 0, 28),
						"muted",
						Enum.Font.BuilderSansMedium,
						15
					)
					y += 28
				end
			end
			local button =
				UI.button(scroll, item.key, "", px(0, y + 1), UDim2.new(1, -gap, 0, 32), "flat")
			local color = if item.disabled
				then "dim"
				elseif item.key == "delete" then "error"
				else "text"
			y += 34
			local title = UI.text(
				button,
				"Label",
				item.label or Language.text(item.key),
				px(inset, 0),
				UDim2.new(1, -inset - 8, 1, 0),
				color,
				nil,
				16
			)
			if item.disabled then
				button.Interactable = false
				title.TextTransparency = 0.42
			end
			button.Activated:Connect(function()
				if not item.disabled then
					hide()
					item.action()
				end
			end)
		end
		panel.Visible = true
	end
	return {
		show = show,
		hide = hide,
		-- Close the menu for an Escape press. True if the menu took the press,
		-- also when its own input handler closed it just before.
		cancel = function(): boolean
			if panel.Visible then
				hide()
				return true
			end
			return os.clock() - escaped < 0.1
		end,
	}
end

return Controls
