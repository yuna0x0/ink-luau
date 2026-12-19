--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local TextService = game:GetService("TextService")
local Search = require(script.Parent.core.Search)
local Caret = require(script.Parent.core.Caret)
local Editing = require(script.Parent.core.Editing)
local Commands = require(script.Parent.Commands)
local Editor = require(script.Parent.core.Editor)
local Language = require(script.Parent.core.Language)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset
local SourceFont = require(script.Parent.SourceFont)
-- Studio's 14 pt Fira Mono uses 17 px rows. The transparent native input
-- uses the closest available advance and supplies Unicode fallback shaping.
local font = Enum.Font.Code
local pad = 12

return function(
	root: Frame,
	parent: Frame,
	popup: any,
	onCursor: (number, number, number, number) -> (),
	definition: (number) -> (() -> ())?,
	onChange: (string, Editor.Document) -> (),
	onSearch: (boolean) -> ()
)
	local size = 17
	local bounds = Vector2.new(1000000, 1000000)
	local function measure(text: string): Vector2
		return TextService:GetTextSize(text, size, font, bounds)
	end
	local function width(text: string): number
		return measure(text).X
	end
	local function nearest(line: string, x: number): number
		return UI.nearest(line, x, width)
	end
	local charWidth = measure(string.rep("X", 100)).X / 100
	local lineHeight = measure("X\nX").Y - measure("X").Y
	local gutter = 49
	local scroll = UI.scroll(parent, "Editor", px(0, 0), UDim2.fromScale(1, 1))
	local backdrop = UI.frame(scroll, "CurrentLine", px(0, 0), px(0, lineHeight), "currentLine")
	local selection = UI.make("Frame", scroll, { Name = "Selection", Size = UDim2.fromScale(1, 1) })
	local searchLayer = UI.make("Frame", scroll, { Name = "Matches", Size = UDim2.fromScale(1, 1) })
	local overlay = UI.make("Frame", scroll, { Name = "Highlight", Size = UDim2.fromScale(1, 1) })
	local box: TextBox = UI.make("TextBox", scroll, {
		Name = "Source",
		ClearTextOnFocus = false,
		MultiLine = true,
		Text = "",
		TextSize = size,
		CodeSize = true,
		Font = font,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTransparency = 1,
		TextColor3 = "text",
		Position = px(0, pad - lineHeight),
		ZIndex = 3,
	})
	-- Keep the space below the line numbers inside the native drag surface.
	local inset = UI.make("UIPadding", box, { PaddingLeft = UDim.new(0, gutter) })
	local caret = UI.frame(scroll, "Cursor", px(0, 0), px(2, lineHeight), "text")
	caret.ZIndex = 4
	caret.Visible = false
	local menu = UI.frame(parent, "Completions", px(0, 0), px(200, 0), "panel")
	menu.ZIndex = 8
	menu.Visible = false
	UI.make("UICorner", menu, { CornerRadius = UDim.new(0, 5) })
	UI.make("UIStroke", menu, { Color = "line" })
	local doc = Editor.scan("")
	local symbols: { Editor.Symbol } = {}
	local diagnostics: { [number]: string } = {}
	local loading = false
	local inserting = false
	local history = Editing.new("")
	local name = ""
	local histories: { [string]: Editing.History } = {}
	local positions: { [string]: Vector2 } = {}
	local generation = 0
	local commands: any
	local apply: (boolean) -> ()
	-- The text of which every view is up to date
	local known = ""
	local native = ""
	local goal: number? = nil
	local dragging = false
	local function setSelection()
		local cursor, anchor = history.now.cursor, history.now.anchor
		local start = if anchor == cursor then -1 else anchor + 1
		if box.CursorPosition ~= cursor + 1 then
			box.CursorPosition = cursor + 1
		end
		if box.SelectionStart ~= start then
			box.SelectionStart = start
		end
	end
	local rows: { any } = {}
	local completion: Editor.Completion? = nil
	local focused = false

	local hits: { number } = {}
	local hitSize = 0
	local bands: { Frame } = {}
	local function paintMatches()
		local top = math.max(1, math.floor((scroll.CanvasPosition.Y - pad) / lineHeight) + 1)
		local bottom = math.min(top + math.ceil(scroll.AbsoluteSize.Y / lineHeight) + 1, #doc.rows)
		local start = doc.offsets[top]
		local used = 0
		if start and #hits > 0 then
			local index = Search.lowerBound(hits, start)
			-- A match that starts above the first row can reach into view.
			if index > 1 and hits[index - 1] + hitSize > start then
				index -= 1
			end
			local x = scroll.CanvasPosition.X
			local edge = x + scroll.AbsoluteSize.X
			local stop = doc.offsets[bottom + 1] or #known + 1
			while hits[index] and hits[index] < stop do
				local at = hits[index]
				local finish = at + hitSize
				local first = Editor.position(doc, at)
				local skip = false
				-- One band for each row of a match that contains line breaks.
				for row = math.max(first, top), bottom do
					local from = doc.offsets[row]
					if from >= finish then
						break
					end
					local text = doc.rows[row].text
					local left = gutter + measure(string.sub(text, 1, math.max(0, at - from))).X
					if left > edge then
						skip = row == first and finish <= from + #text
						continue
					end
					local last = math.min(#text, finish - from)
					local right = gutter + measure(string.sub(text, 1, last)).X
					if finish > from + #text then
						right += charWidth
					end
					if right > x then
						used += 1
						local band = bands[used]
						if not band then
							band = UI.frame(searchLayer, "Match", px(0, 0), px(0, 0), "warning")
							band.BackgroundTransparency = 0.76
							bands[used] = band
						end
						band.Position = px(left, pad + (row - 1) * lineHeight)
						band.Size = px(math.max(2, right - left), lineHeight)
						band.Visible = true
					end
				end
				-- The other matches of a row that ends beyond the right edge are hidden too.
				index = if skip
					then Search.lowerBound(hits, doc.offsets[first + 1] or stop)
					else index + 1
			end
		end
		for i = used + 1, #bands do
			bands[i].Visible = false
		end
	end
	-- Moving to a match changes the native selection. Keep the search range
	-- underneath it until Find closes or returns to the whole file.
	local scope: Search.Scope? = nil
	local function paintRange(band: Frame, index: number, a: number, b: number)
		local start = doc.offsets[index]
		local line = doc.rows[index]
		if not start or not line or a >= b or b <= start or a > start + #line.text then
			band.Visible = false
			return
		end
		local left = measure(string.sub(line.text, 1, math.max(0, a - start))).X
		local right = measure(string.sub(line.text, 1, b - start)).X
		if b > start + #line.text then
			right += charWidth
		end
		band.Position = px(gutter + left, pad + (index - 1) * lineHeight)
		band.Size = px(math.max(2, right - left), lineHeight)
		band.Visible = true
	end
	local function paintSelection()
		local region = scope
		local a, b = Editing.range(history.now)
		local first = math.max(1, math.floor((scroll.CanvasPosition.Y - pad) / lineHeight) + 1)
		for i, view in rows do
			local index = first + i - 1
			if region then
				paintRange(view.scope, index, region.first, region.limit)
			else
				view.scope.Visible = false
			end
			paintRange(view.band, index, a, b)
			view.band.BackgroundTransparency = if focused or #hits > 0 then 0.51 else 0.79
		end
	end

	local function paint()
		local first = math.max(1, math.floor((scroll.CanvasPosition.Y - pad) / lineHeight) + 1)
		local count = math.ceil(scroll.AbsoluteSize.Y / lineHeight) + 2
		for i = 1, math.max(#rows, count) do
			local index = first + i - 1
			local row = doc.rows[index]
			local view = rows[i]
			if row and i <= count then
				if not view then
					local number = UI.text(
						overlay,
						"Line",
						"",
						px(0, 0),
						px(gutter - 15, lineHeight),
						"dim",
						Enum.Font.RobotoMono,
						math.min(size, 20),
						true
					)
					number.TextXAlignment = Enum.TextXAlignment.Right
					local text = UI.text(
						overlay,
						"Code",
						"",
						px(0, 0),
						px(0, lineHeight),
						"text",
						font,
						size,
						true
					)
					text.RichText = true
					text.TextTruncate = Enum.TextTruncate.None
					local mark =
						UI.frame(overlay, "Diagnostic", px(0, 0), px(3, lineHeight), "error")
					local region = UI.frame(selection, "Scope", px(0, 0), px(0, 0), "accent")
					region.BackgroundTransparency = 0.82
					local band = UI.frame(selection, "Range", px(0, 0), px(0, 0), "accent")
					view = {
						number = number,
						text = text,
						mark = mark,
						band = band,
						scope = region,
						draw = SourceFont(text, charWidth, lineHeight),
					}
					rows[i] = view
				end
				local y = pad + (index - 1) * lineHeight
				local severity = diagnostics[index]
				local tint = if severity == "Error" then "error" else "warning"
				view.number.Visible = true
				UI.paint(view.number, "TextColor3", if severity then tint else "dim")
				view.number.Position = px(0, y)
				view.number.Text = tostring(index)
				view.mark.Visible = severity ~= nil
				UI.paint(view.mark, "BackgroundColor3", tint)
				view.mark.Position = px(0, y)
				view.text.Visible = true
				view.text.Position = px(gutter, y)
				view.text.Size = px(box.Size.X.Offset - gutter, lineHeight)
				view.draw(row)
			elseif view then
				view.number.Visible = false
				view.mark.Visible = false
				view.text.Visible = false
			end
		end
		paintSelection()
		paintMatches()
	end

	local function layout()
		local contentWidth = math.ceil(doc.longest * charWidth)
		if string.find(known, "\t", 1, true) then
			for _, row in doc.rows do
				if string.find(row.text, "\t", 1, true) then
					contentWidth = math.max(contentWidth, width(row.text))
				end
			end
		end
		local width = math.max(scroll.AbsoluteSize.X - gutter - 12, contentWidth + 14)
		local height = math.max(scroll.AbsoluteSize.Y - pad * 2 - 6, (#doc.rows + 1) * lineHeight)
		scroll.CanvasSize = px(width + gutter + 4, height + pad * 2)
		local window = scroll.AbsoluteWindowSize
		box.Size = px(
			math.max(width + gutter, window.X),
			math.max(height + lineHeight * 2, window.Y + lineHeight - pad)
		)
		backdrop.Size = px(width + gutter, lineHeight)
		paint()
	end

	local function hide()
		menu.Visible = false
		completion = nil
	end

	local function insert(item: Editor.Symbol)
		if not completion then
			return
		end
		local text, cursor = Editor.apply(known, completion, item)
		Editing.record(history, { text = text, cursor = cursor, anchor = cursor })
		apply(true)
	end

	local function cursorChanged(showMenu: boolean, reveal: boolean?)
		if loading then
			return
		end
		local cursor = history.now.cursor
		local selected = history.now.anchor ~= cursor
		caret.Visible = focused
		backdrop.Visible = focused and not selected
		paintSelection()
		if selected or not focused then
			hide()
		end
		local index, col = Editor.position(doc, cursor)
		if commands then
			commands.syncCount()
		end
		local characters, lines = Editor.selection(doc, known, cursor, history.now.anchor)
		onCursor(index, Editor.column(doc.rows[index], col), characters, lines)
		local x = gutter + measure(string.sub(doc.rows[index].text, 1, col)).X
		local y = pad + (index - 1) * lineHeight
		caret.Position = px(x, y)
		backdrop.Position = px(0, y)
		local frame = scroll.AbsoluteWindowSize
		if not reveal or frame.X < 35 or frame.Y < lineHeight + 16 then
			return
		end
		local pos = scroll.CanvasPosition
		local sx = if col == 0 then 0 else math.max(0, math.clamp(pos.X, x - frame.X + 24, x - 10))
		local sy = if index == 1
			then 0
			else math.max(0, math.clamp(pos.Y, y - frame.Y + lineHeight + 10, y - 6))
		if pos.X ~= sx or pos.Y ~= sy then
			scroll.CanvasPosition = Vector2.new(sx, sy)
		end
		if not showMenu or inserting or selected or not focused then
			return
		end
		hide()
		local options = Editor.complete(doc, cursor, symbols)
		if not options then
			return
		end
		completion = options
		UI.clear(menu)
		local height = #options.items * 27 + 8
		menu.Size = px(222, height)
		menu.Position = px(
			math.clamp(x - sx, 0, math.max(0, frame.X - 224)),
			scroll.Position.Y.Offset
				+ (
					if y - sy + lineHeight + height < frame.Y
						then y - sy + lineHeight + 2
						else math.max(0, y - sy - height)
				)
		)
		for i, item in options.items do
			local button =
				UI.button(menu, "Suggestion", "", px(4, 4 + (i - 1) * 27), px(214, 27), "flat")
			UI.text(button, "Name", item.name, px(7, 0), px(123, 27), "text", font, 17)
			local kind = UI.text(
				button,
				"Type",
				Language.term(item.kind),
				px(130, 0),
				px(77, 27),
				"muted",
				nil,
				14
			)
			kind.TextXAlignment = Enum.TextXAlignment.Right
			button.MouseButton1Down:Connect(function()
				insert(item)
			end)
		end
		menu.Visible = true
	end

	local function update(text: string)
		if known == text then
			return
		end
		known = text
		doc = Editor.scan(text, doc)
		diagnostics = {}
		layout()
		onChange(text, doc)
		commands.update()
	end

	-- Restore the selection after CaptureFocus, which moves the native cursor.
	function apply(focus: boolean)
		if not box.Parent or name == "" then
			return
		end
		hide()
		loading = true
		inserting = true
		local s = history.now
		goal = nil
		if s.text ~= known or box.Text ~= native then
			native = Caret.input(s.text)
			box.Text = native
		end
		update(s.text)
		if focus and not box:IsFocused() then
			box:CaptureFocus()
		end
		focused = box:IsFocused()
		if focused then
			setSelection()
		end
		loading = false
		cursorChanged(false, true)
		task.defer(function()
			inserting = false
		end)
	end
	commands = Commands(
		root,
		parent,
		scroll,
		popup,
		function()
			return history
		end,
		apply,
		function(nextHits, sizeOfMatch, range)
			hits, hitSize, scope = nextHits, sizeOfMatch, range
			paintSelection()
			paintMatches()
		end,
		onSearch
	)

	local function sync()
		if loading or name == "" or box.Text == native then
			return
		end
		local raw = box.Text
		-- A paste can carry Windows line endings.
		local clean = Editing.breaks(raw)
		if clean ~= raw then
			local at = Editing.shift(raw, box.CursorPosition)
			local start = Editing.shift(raw, box.SelectionStart)
			loading = true
			box.Text = clean
			if box:IsFocused() then
				box.CursorPosition = at
				box.SelectionStart = start
			end
			loading = false
			raw = clean
		end
		local text = Caret.read(known, raw, box.CursorPosition)
		native = Caret.input(text)
		goal = nil
		if native ~= raw then
			loading = true
			box.Text = native
			if box:IsFocused() then
				setSelection()
			end
			loading = false
		end
		if text == known then
			return
		end
		local cursor, anchor = Caret.range(#text, box.CursorPosition, box.SelectionStart)
		if box.CursorPosition < 1 then
			cursor = math.min(#text + 1, history.now.cursor)
			anchor = cursor
		end
		Editing.record(history, { text = text, cursor = cursor, anchor = anchor }, os.clock())
		update(text)
		cursorChanged(true, true)
	end
	local function moved()
		if loading or name == "" or box.CursorPosition < 1 or not box:IsFocused() then
			return
		end
		sync()
		local cursor, anchor = box.CursorPosition, box.SelectionStart
		local at, start = Caret.range(#known, cursor, anchor)
		local now = history.now
		if
			at == now.cursor
			and start == now.anchor
			and not Caret.needsSync(now, cursor, anchor, dragging)
		then
			return
		end
		if dragging then
			goal = nil
		else
			at, start, goal = Caret.move(doc, now, cursor, anchor, goal, width, nearest)
		end
		history.typing = nil
		Editing.selectRange(history, at, start)
		if Caret.needsSync(now, cursor, anchor, dragging) then
			loading = true
			setSelection()
			loading = false
		end
		hide()
		cursorChanged(false, true)
	end
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		paint()
		hide()
	end)
	-- Studio may report the new cursor before it writes the edit, and the
	-- selection anchor can arrive last. Read all three together once per input.
	local pending: number? = nil
	local function queue()
		if loading or pending == generation then
			return
		end
		local version = generation
		pending = version
		task.defer(function()
			if version ~= generation or not box.Parent then
				return
			end
			pending = nil
			sync()
			moved()
		end)
	end
	box:GetPropertyChangedSignal("Text"):Connect(queue)
	box:GetPropertyChangedSignal("CursorPosition"):Connect(queue)
	box:GetPropertyChangedSignal("SelectionStart"):Connect(queue)
	box.Focused:Connect(function()
		focused = true
		goal = nil
		queue()
		-- Wait for the new cursor before scrolling. The old one may be off screen.
		cursorChanged(false, false)
	end)
	-- Escape closes one layer: the context menu, then the suggestions, then the
	-- search bar. Studio releases the focus of a text box on that key, so the
	-- source takes it back when something was closed.
	local cancelled = 0
	local function cancel()
		-- One press can arrive as InputBegan and as FocusLost.
		if os.clock() - cancelled < 0.1 then
			return
		end
		cancelled = os.clock()
		if not popup.cancel() then
			if menu.Visible then
				hide()
			elseif commands.searching() then
				commands.close()
			else
				return
			end
		end
		local version = generation
		task.defer(function()
			if box.Parent and version == generation and name ~= "" then
				apply(true)
			end
		end)
	end
	box.FocusLost:Connect(function(_, input)
		focused, dragging, goal = false, false, nil
		caret.Visible = false
		backdrop.Visible = false
		paintSelection()
		if input and input.KeyCode == Enum.KeyCode.Escape then
			cancel()
		end
		-- A click on a suggestion takes the focus before it arrives there.
		task.delay(0.2, function()
			if not focused and menu.Parent then
				hide()
			end
		end)
	end)

	local function byteAt(index: number, x: number): number
		if index > #doc.rows then
			return #known + 1
		end
		return doc.offsets[index] + nearest(doc.rows[index].text, x - gutter)
	end
	local function pointer(input: InputObject)
		local button = input.UserInputType
		if
			button ~= Enum.UserInputType.MouseButton1
			and button ~= Enum.UserInputType.MouseButton2
		then
			return
		end
		local at = Vector2.new(input.Position.X, input.Position.Y)
		local pos = at - box.AbsolutePosition
		local line = math.max(1, math.floor(pos.Y / lineHeight))
		if button == Enum.UserInputType.MouseButton2 then
			local point = byteAt(line, pos.X)
			local a, b = Editing.range(history.now)
			if point < a or point >= b then
				Editing.selectRange(history, point, -1)
			end
			apply(true)
			hide()
			commands.show(at, false, definition(point))
		else
			dragging, goal = true, nil
			popup.hide()
			if input:IsModifierKeyDown(Enum.ModifierKey.Alt) then
				local jump = definition(byteAt(line, pos.X))
				if jump then
					task.defer(jump)
					return
				end
			end
			if pos.X < gutter and line <= #doc.rows then
				Editing.selectRange(history, doc.offsets[line + 1] or #known + 1, doc.offsets[line])
				apply(true)
			end
		end
	end
	local function release(input: InputObject)
		if dragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
			-- A click in the space below the file may end without another cursor event.
			queue()
		end
	end
	scroll.InputEnded:Connect(release)
	box.InputEnded:Connect(release)
	scroll.InputBegan:Connect(pointer)
	box.InputBegan:Connect(function(input)
		pointer(input)
		if input.KeyCode == Enum.KeyCode.Escape then
			cancel()
		elseif box:IsFocused() and commands.shortcut(input) then
			return
		elseif
			input.UserInputType == Enum.UserInputType.Keyboard
			and box:IsFocused()
			and (
				input:IsModifierKeyDown(Enum.ModifierKey.Ctrl)
				or input:IsModifierKeyDown(Enum.ModifierKey.Meta)
			)
		then
			local key = input.KeyCode
			if key == Enum.KeyCode.Slash then
				commands.command("comment")
			elseif key == Enum.KeyCode.Z then
				commands.command(
					if input:IsModifierKeyDown(Enum.ModifierKey.Shift) then "redo" else "undo"
				)
			elseif key == Enum.KeyCode.Y then
				commands.command("redo")
			end
		end
	end)
	local function detach()
		sync()
		generation += 1
		dragging, goal = false, nil
		if name ~= "" then
			positions[name] = scroll.CanvasPosition
		end
		name = ""
		commands.close()
		hide()
		if box:IsFocused() then
			box:ReleaseFocus()
		end
		focused = false
		caret.Visible = false
		backdrop.Visible = false
	end
	return {
		sync = sync,
		command = commands.command,
		toggleSearch = commands.toggleSearch,
		searchHistory = commands.searchHistory,
		editMenu = function(at: Vector2)
			hide()
			commands.show(at, true, nil)
		end,
		reset = function()
			detach()
			histories, positions = {}, {}
			commands.reset()
		end,
		rename = function(old: string, new: string)
			histories[new], histories[old] = histories[old], nil
			positions[new], positions[old] = positions[old], nil
			if name == old then
				name = new
			end
		end,
		forget = function(file: string)
			histories[file], positions[file] = nil, nil
			if name == file then
				name = ""
			end
		end,
		show = function(file: string, text: string, data: Editor.Document)
			detach()
			loading = true
			name = file
			history = histories[name] or Editing.new(text)
			if history.now.text ~= text then
				history = Editing.new(text)
			end
			if name ~= "" then
				histories[name] = history
			end
			doc = data
			known = text
			native = Caret.input(text)
			box.Text = native
			diagnostics = {}
			layout()
			scroll.CanvasPosition = positions[name] or Vector2.zero
			loading = false
			cursorChanged(false, false)
		end,
		focus = function()
			apply(true)
		end,
		symbols = function(items: { Editor.Symbol })
			symbols = items
		end,
		markers = function(items: { [number]: string })
			diagnostics = items
			paint()
		end,
		resize = function(points: number)
			local nextSize = math.round(points * 17 / 14)
			if nextSize == size then
				return
			end
			hide()
			local oldHeight, oldAdvance = lineHeight, charWidth
			size = nextSize
			box.TextSize = size
			charWidth = measure(string.rep("X", 100)).X / 100
			lineHeight = measure("X\nX").Y - measure("X").Y
			local ratio = Vector2.new(charWidth / oldAdvance, lineHeight / oldHeight)
			local offset = scroll.CanvasPosition * ratio
			for file, pos in positions do
				positions[file] = pos * ratio
			end
			gutter = math.max(49, math.ceil(charWidth * 4) + 15)
			goal = nil
			inset.PaddingLeft = UDim.new(0, gutter)
			box.Position = px(0, pad - lineHeight)
			caret.Size = px(2, lineHeight)
			UI.clear(overlay)
			UI.clear(selection)
			table.clear(rows)
			layout()
			scroll.CanvasPosition = offset
			cursorChanged(false, false)
		end,
		recolor = paint,
		jump = function(line: number)
			local version = generation
			task.defer(function()
				if not box.Parent or version ~= generation then
					return
				end
				Editing.selectRange(history, doc.offsets[line] or 1, -1)
				apply(true)
			end)
		end,
	}
end
