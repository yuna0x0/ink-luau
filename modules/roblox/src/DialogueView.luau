--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- A dialogue box: shows a turn line by line, then its choices. Works with
-- mouse, touch, keyboard and gamepad, on phones, tablets, computers and TVs. It
-- does not know the server, so it also fits a story that runs on the client.
-- Copy and change it to fit the game.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Layout = require(script.Parent.core.Layout)
local Session = require(script.Parent.core.Session)
local Tags = require(script.Parent.core.Tags)

export type Line = Session.Line
export type Turn = Session.Turn
export type Choice = Session.Choice

export type Options = {
	-- Usually the `PlayerGui`
	parent: Instance,
	-- The player made a choice. Send its `index` to the server.
	onChoose: (index: number) -> (),
	-- The last line was closed and there are no choices.
	onClose: (() -> ())?,
	-- A line appeared. The place for animations, sounds and the camera.
	onLine: ((line: Session.Line) -> ())?,
	-- A character of the line appeared, also a space. The place for a typing
	-- sound. Not called for the rest of a line that the player completes.
	onType: ((line: Session.Line, character: string) -> ())?,
	-- Returns the text to show for a line or a choice.
	translate: ((item: { text: string, tags: { string } }) -> string)?,
	-- Returns the displayed name without changing the speaker tag.
	translateSpeaker: ((speaker: string) -> string)?,
}

type ViewData = {
	_options: Options,
	_gui: ScreenGui,
	_box: TextButton,
	_body: ScrollingFrame,
	_text: TextLabel,
	_plate: Frame,
	_speaker: TextLabel,
	_mark: TextLabel,
	_markIcon: ImageLabel,
	_choices: ScrollingFrame,
	_list: UIListLayout,
	_noOutline: Frame,
	_scales: { UIScale },
	_connections: { RBXScriptConnection },
	_turn: Session.Turn?,
	_line: number,
	-- Characters shown so far, nil when the line is complete
	_typed: number?,
	_characters: { string },
	_choosing: boolean,
	_open: boolean,
	-- Whether a new size is reached with a movement
	_animated: boolean,
}

local CHARACTERS_PER_SECOND = 45
local BUTTON_PADDING = 10
local CHOICE_PADDING = 20
-- Size of the key or button in a choice
local HINT = 32
local BOX_TRANSPARENCY = 0.1
local CHOICE_TRANSPARENCY = 0.15
-- The ▼ moves this far, this often in a second.
local MARK_DISTANCE = 6
local MARK_SPEED = 1.2

local DARK = Color3.fromRGB(24, 24, 27)
local LIGHT = Color3.fromRGB(242, 242, 242)
local FONT = Font.fromEnum(Enum.Font.BuilderSansMedium)
local FONT_BOLD = Font.fromEnum(Enum.Font.BuilderSansBold)

local DialogueView = {}
local methods = {}
methods.__index = methods

export type DialogueView = typeof(setmetatable({} :: ViewData, methods))

local function make(class: string, parent: Instance, properties: { [string]: any }): any
	local object = Instance.new(class) :: any
	for name, value in properties do
		object[name] = value
	end
	object.Parent = parent
	return object
end

-- Story text can contain what a player typed, so RichText stays off.
local function label(class: string, parent: Instance, properties: { [string]: any }): any
	local object = make(class, parent, {
		AutoLocalize = false,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = FONT,
		RichText = false,
		Size = UDim2.fromScale(1, 0),
		Text = "",
		TextColor3 = LIGHT,
		TextSize = Layout.TEXT,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	for name, value in properties do
		object[name] = value
	end
	return object
end

local function padding(parent: Instance, x: number, y: number)
	make("UIPadding", parent, {
		PaddingBottom = UDim.new(0, y),
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y),
	})
end

local function tween(object: Instance, seconds: number, goal: { [string]: any }, delay: number?)
	if GuiService.ReducedMotionEnabled then
		for name, value in goal do
			(object :: any)[name] = value
		end
		return
	end
	local style, direction = Enum.EasingStyle.Quint, Enum.EasingDirection.Out
	TweenService
		:Create(object, TweenInfo.new(seconds, style, direction, 0, false, delay or 0), goal)
		:Play()
end

local function usesGamepad(): boolean
	local preferred = UserInputService.PreferredInput
	return preferred == Enum.PreferredInput.Gamepad or preferred == Enum.PreferredInput.MicroGamepad
end

-- A player can ask for less transparent backgrounds.
local function transparency(value: number): number
	return value * GuiService.PreferredTransparency
end

-- Shows a scroll bar only where there is something to scroll. With a thickness
-- of 0 alone, Roblox still draws a thin line.
local function setScrolling(frame: ScrollingFrame, on: boolean)
	frame.Active = on
	frame.ScrollingEnabled = on
	frame.ScrollBarImageTransparency = if on then 0.4 else 1
	frame.ScrollBarThickness = if on then 6 else 0
end

-- Fits the view to the screen and its content.
local function fit(self: DialogueView)
	local screen = self._gui.AbsoluteSize
	if not self._open or screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local before = self._scales[1].Scale
	local layout = Layout.compute(
		screen.X,
		screen.Y,
		self._text.AbsoluteSize.Y / before,
		if self._choosing then self._list.AbsoluteContentSize.Y / before else 0,
		GuiService.ViewportDisplaySize == Enum.DisplaySize.Large
	)
	local scale = layout.scale
	for _, object in self._scales do
		object.Scale = scale
	end

	local bottom = -layout.margin * scale
	local goal = {
		BackgroundTransparency = transparency(BOX_TRANSPARENCY),
		Position = UDim2.new(0.5, 0, 1, bottom),
		Size = UDim2.fromOffset(layout.width, layout.height),
	}
	if self._animated then
		tween(self._box, 0.25, goal)
	else
		self._box.BackgroundTransparency = goal.BackgroundTransparency
		self._box.Position, self._box.Size = goal.Position, goal.Size
	end
	setScrolling(self._body, layout.textScrolls)

	local right = (layout.width / 2 - layout.choicesWidth) * scale
	self._choices.Position = UDim2.new(0.5, right, 1, bottom - (layout.height + layout.gap) * scale)
	self._choices.Size = UDim2.fromOffset(layout.choicesWidth, layout.choicesHeight)
	setScrolling(self._choices, layout.choicesScroll)
	for _, child in self._choices:GetChildren() do
		local limit = child:FindFirstChildWhichIsA("UISizeConstraint")
		if limit then
			-- The minimum of a button with AutomaticSize is without its padding.
			limit.MinSize = Vector2.new(0, layout.button - 2 * BUTTON_PADDING)
		end
	end
end

-- Where the box is while it is closed: below the screen
local function closedPosition(self: DialogueView): UDim2
	local height = self._box.Size.Y.Offset + Layout.NAME
	return UDim2.new(0.5, 0, 1, height * self._scales[1].Scale + 20)
end

-- Shows how to pick a choice: a key with its number, the button of a gamepad on
-- the selected choice, or nothing for a finger.
local function showHint(button: any, selected: boolean)
	local gamepad = usesGamepad()
	local keyboard = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	button.UIPadding.PaddingLeft =
		UDim.new(0, if gamepad or keyboard then CHOICE_PADDING + HINT + 14 else CHOICE_PADDING)
	button.Key.Visible = keyboard and button.LayoutOrder <= 9
	button.Icon.Visible = gamepad and selected
	button.Icon.Image = if gamepad
		then UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonA)
		else ""
end

-- A player with a gamepad sees its button instead of the ▼.
local function showInput(self: DialogueView)
	local gamepad = usesGamepad()
	self._mark.TextTransparency = if gamepad then 1 else 0
	self._markIcon.Visible = gamepad
	self._markIcon.Image = if gamepad
		then UserInputService:GetImageForKeyCode(Enum.KeyCode.ButtonA)
		else ""
	for _, child in self._choices:GetChildren() do
		if child:IsA("GuiButton") then
			showHint(child, GuiService.SelectedObject == child)
		end
	end
end

-- A gamepad needs a selected button.
local function selectButton(self: DialogueView)
	if not self._turn or not usesGamepad() then
		return
	end
	local target: GuiObject? = self._box
	if self._choosing then
		target = self._choices:FindFirstChild("Choice1") :: GuiObject?
	end
	GuiService.SelectedObject = target
end

local function showChoices(self: DialogueView)
	local turn = self._turn :: Session.Turn
	self._choosing = true
	self._choices.CanvasPosition = Vector2.zero
	self._choices.Visible = true
	for _, choice in turn.choices do
		local text = if self._options.translate
			then self._options.translate(choice)
			else choice.text
		local button = label("TextButton", self._choices, {
			AutoButtonColor = false,
			BackgroundColor3 = DARK,
			LayoutOrder = choice.index,
			Name = `Choice{choice.index}`,
			SelectionImageObject = self._noOutline,
			Text = text,
			TextSize = 24,
			TextTransparency = 1,
			TextYAlignment = Enum.TextYAlignment.Center,
		})
		padding(button, CHOICE_PADDING, BUTTON_PADDING)
		local key = make("Frame", button, {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Name = "Key",
			Position = UDim2.new(0, -HINT - 14, 0.5, 0),
			Size = UDim2.fromOffset(HINT, HINT),
		})
		make("UICorner", key, { CornerRadius = UDim.new(0, 7) })
		local border = make("UIStroke", key, {
			Color = LIGHT,
			Thickness = 2,
			Transparency = 1,
		})
		local number = label("TextLabel", key, {
			AutomaticSize = Enum.AutomaticSize.None,
			FontFace = FONT_BOLD,
			Size = UDim2.fromScale(1, 1),
			Text = tostring(choice.index),
			TextSize = 20,
			TextTransparency = 1,
			TextWrapped = false,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		})
		local icon = make("ImageLabel", button, {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Name = "Icon",
			Position = UDim2.new(0, -HINT - 14, 0.5, 0),
			Size = UDim2.fromOffset(HINT, HINT),
		})
		make("UISizeConstraint", button, {})
		make("UICorner", button, { CornerRadius = UDim.new(0, 10) })
		local delay = 0.06 * math.min(choice.index - 1, 6)
		tween(
			button,
			0.25,
			{ BackgroundTransparency = transparency(CHOICE_TRANSPARENCY), TextTransparency = 0 },
			delay
		)
		tween(border, 0.25, { Transparency = 0.35 }, delay)
		tween(number, 0.25, { TextTransparency = 0 }, delay)
		local function highlight(on: boolean)
			tween(button, 0.12, {
				BackgroundColor3 = if on then LIGHT else DARK,
				TextColor3 = if on then DARK else LIGHT,
			})
			tween(border, 0.12, { Color = if on then DARK else LIGHT })
			tween(number, 0.12, { TextColor3 = if on then DARK else LIGHT })
			icon.ImageColor3 = if on then DARK else LIGHT
			showHint(button, on)
		end
		showHint(button, false)
		button.MouseEnter:Connect(function()
			highlight(true)
		end)
		button.MouseLeave:Connect(function()
			highlight(false)
		end)
		button.SelectionGained:Connect(function()
			highlight(true)
		end)
		button.SelectionLost:Connect(function()
			highlight(false)
		end)
		button.Activated:Connect(function()
			if self._turn == turn then
				self:Choose(choice.index)
			end
		end)
	end
	fit(self)
	selectButton(self)
end

local function showLine(self: DialogueView, index: number)
	local turn = self._turn :: Session.Turn
	local line = turn.lines[index]
	self._line = index
	self._choosing = false
	self._choices.Visible = false
	if line then
		local speaker = Tags.find(line.tags, "speaker")
		local translateSpeaker = self._options.translateSpeaker
		self._speaker.Text = if speaker and translateSpeaker
			then translateSpeaker(speaker)
			else speaker or ""
		self._plate.Visible = speaker ~= nil
		self._text.Text = if self._options.translate
			then self._options.translate(line)
			else line.text
	end
	-- Choices can follow without a new line. The last one stays visible then.
	if not line or GuiService.ReducedMotionEnabled then
		self._typed = nil
		self._text.MaxVisibleGraphemes = -1
	else
		self._typed = 0
		self._text.MaxVisibleGraphemes = 0
		self._characters = {}
		for first, last in utf8.graphemes(self._text.Text) do
			table.insert(self._characters, string.sub(self._text.Text, first, last))
		end
	end
	self._body.CanvasPosition = Vector2.zero
	fit(self)
	selectButton(self)
	if line and self._options.onLine then
		task.spawn(self._options.onLine, line)
	end
	if not self._typed and index >= #turn.lines and #turn.choices > 0 then
		showChoices(self)
	end
end

local function completeLine(self: DialogueView)
	local turn = self._turn :: Session.Turn
	self._typed = nil
	self._text.MaxVisibleGraphemes = -1
	if self._line >= #turn.lines and #turn.choices > 0 then
		showChoices(self)
	end
end

-- Creates the interface, hidden until the first turn.
function DialogueView.new(options: Options): DialogueView
	local gui = make("ScreenGui", options.parent, {
		-- Ink provides the final text, including formatted values and choices.
		AutoLocalize = false,
		DisplayOrder = 10,
		Enabled = false,
		Name = "InkDialogue",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	-- The colors of a choice and the mark in the box show the selection of a
	-- gamepad, so the outline of Roblox is not needed.
	local noOutline = make("Frame", gui, {
		BackgroundTransparency = 1,
		Name = "NoOutline",
		Size = UDim2.new(),
	})
	-- The whole box is the button for the next line.
	local box = make("TextButton", gui, {
		AnchorPoint = Vector2.new(0.5, 1),
		AutoButtonColor = false,
		BackgroundColor3 = DARK,
		Name = "Box",
		SelectionImageObject = noOutline,
		Text = "",
	})
	make("UICorner", box, { CornerRadius = UDim.new(0, 16) })
	local body = make("ScrollingFrame", box, {
		Active = false,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		Name = "Body",
		Position = UDim2.fromOffset(Layout.PADDING_X, Layout.PADDING_Y),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
		Size = UDim2.new(1, -2 * Layout.PADDING_X - Layout.MARK, 1, -2 * Layout.PADDING_Y),
	})
	local text = label("TextLabel", body, { LineHeight = Layout.LINE_HEIGHT, Name = "Line" })
	local plate = make("Frame", box, {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = LIGHT,
		Name = "Plate",
		Position = UDim2.fromOffset(Layout.PADDING_X - 14, -Layout.NAME),
		Visible = false,
	})
	make("UICorner", plate, { CornerRadius = UDim.new(0, 8) })
	padding(plate, 14, 5)
	local speaker = label("TextLabel", plate, {
		AutomaticSize = Enum.AutomaticSize.XY,
		FontFace = FONT_BOLD,
		Name = "Speaker",
		Size = UDim2.new(),
		TextColor3 = DARK,
		TextSize = 24,
		TextWrapped = false,
	})
	local mark = label("TextLabel", box, {
		AnchorPoint = Vector2.new(1, 1),
		AutomaticSize = Enum.AutomaticSize.None,
		Name = "Mark",
		Size = UDim2.fromOffset(Layout.MARK, Layout.MARK),
		Text = "▼",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
	})
	local markIcon = make("ImageLabel", mark, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Name = "Icon",
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(34, 34),
		Visible = false,
	})
	local choices = make("ScrollingFrame", gui, {
		AnchorPoint = Vector2.new(0, 1),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		Name = "Choices",
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Selectable = false,
		-- The selection of a gamepad stays in the list.
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
		SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
		SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
		SelectionGroup = true,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		Visible = false,
	})
	local list = make("UIListLayout", choices, {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	local self: DialogueView = setmetatable({
		_options = options,
		_gui = gui,
		_box = box,
		_body = body,
		_text = text,
		_plate = plate,
		_speaker = speaker,
		_mark = mark,
		_markIcon = markIcon,
		_choices = choices,
		_list = list,
		_noOutline = noOutline,
		_scales = { make("UIScale", box, {}), make("UIScale", choices, {}) },
		_connections = {},
		_line = 0,
		_characters = {},
		_choosing = false,
		_open = false,
		_animated = false,
	}, methods)

	local function refit()
		fit(self)
	end
	showInput(self)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	text:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refit)
	for _, name in { "PreferredTransparency", "ViewportDisplaySize" } do
		table.insert(
			self._connections,
			GuiService:GetPropertyChangedSignal(name :: any):Connect(refit)
		)
	end
	box.Activated:Connect(function()
		self:Next()
	end)
	table.insert(
		self._connections,
		UserInputService.InputBegan:Connect(function(input, processed)
			if processed or not self._turn then
				return
			end
			local number = input.KeyCode.Value - Enum.KeyCode.Zero.Value
			if input.KeyCode == Enum.KeyCode.Return then
				self:Next()
			elseif self._choosing and number >= 1 and number <= 9 then
				self:Choose(number)
			end
		end)
	)
	table.insert(
		self._connections,
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			showInput(self)
			if not GuiService.SelectedObject then
				selectButton(self)
			end
		end)
	)
	table.insert(
		self._connections,
		RunService.Heartbeat:Connect(function(seconds)
			local typed = self._typed
			if typed then
				local characters = self._characters
				local shown = math.floor(typed)
				typed = math.min(typed + seconds * CHARACTERS_PER_SECOND, #characters)
				self._typed = typed
				self._text.MaxVisibleGraphemes = math.floor(typed)
				local line = (self._turn :: Session.Turn).lines[self._line]
				if typed >= #characters then
					completeLine(self)
				end
				if self._options.onType then
					for index = shown + 1, math.floor(typed) do
						task.spawn(self._options.onType, line, characters[index])
					end
				end
			end
			-- The ▼ appears when the line is complete, and moves up and down.
			local waits = self._turn ~= nil and not self._typed and not self._choosing
			mark.Visible = waits
			if waits then
				local phase = if GuiService.ReducedMotionEnabled
					then 0
					else math.abs(math.sin(os.clock() * math.pi * MARK_SPEED))
				mark.Position = UDim2.new(1, -18, 1, -12 - phase * MARK_DISTANCE)
			end
		end)
	)
	return self
end

-- Shows the lines of a turn one after the other, then its choices.
function methods.Show(self: DialogueView, turn: Session.Turn)
	for _, child in self._choices:GetChildren() do
		if child:IsA("GuiButton") then
			child:Destroy()
		end
	end
	self._turn = turn
	if #turn.lines == 0 and #turn.choices == 0 then
		self:Hide()
		if self._options.onClose then
			self._options.onClose()
		end
		return
	end
	if self._open then
		showLine(self, 1)
		return
	end
	self._plate.Visible = false
	self._text.Text = ""
	self._gui.Enabled = true
	self._open = true
	self._animated = false
	showLine(self, 1)
	local position = self._box.Position
	self._box.Position = closedPosition(self)
	tween(self._box, 0.4, { Position = position })
	self._animated = true
end

-- Whether the dialogue box is open, including the wait for the next turn.
function methods.IsOpen(self: DialogueView): boolean
	return self._open
end

-- Whether the current line is still appearing one character at a time.
function methods.IsTyping(self: DialogueView): boolean
	return self._typed ~= nil
end

-- Whether the player can select a displayed choice.
function methods.IsChoosing(self: DialogueView): boolean
	return self._choosing
end

-- Completes the line, or goes to the next one.
function methods.Next(self: DialogueView)
	local turn = self._turn
	if not turn or self._choosing then
		return
	elseif self._typed then
		completeLine(self)
	elseif self._line < #turn.lines then
		showLine(self, self._line + 1)
	elseif #turn.choices == 0 then
		self:Hide()
		if self._options.onClose then
			self._options.onClose()
		end
	end
end

-- Makes a choice, as a click on it does.
function methods.Choose(self: DialogueView, index: number)
	local turn = self._turn
	if turn and self._choosing and turn.choices[index] then
		-- The box stays until the next turn arrives.
		self._turn = nil
		self._choosing = false
		self._choices.Visible = false
		self._options.onChoose(index)
	end
end

-- Closes the dialogue box.
function methods.Hide(self: DialogueView)
	self._turn = nil
	self._typed = nil
	self._choosing = false
	self._choices.Visible = false
	if self._open then
		self._open = false
		tween(self._box, 0.3, { Position = closedPosition(self) })
		task.delay(0.3, function()
			if not self._open then
				self._gui.Enabled = false
			end
		end)
	end
	local selected = GuiService.SelectedObject
	if selected and selected:IsDescendantOf(self._gui) then
		GuiService.SelectedObject = nil
	end
end

-- Removes the interface and its connections.
function methods.Destroy(self: DialogueView)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	self._turn = nil
	self._typed = nil
	self._open = false
	self._choosing = false
	self._gui:Destroy()
end

return DialogueView
