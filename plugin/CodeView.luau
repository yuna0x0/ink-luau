--!strict

local TextService = game:GetService("TextService")
local Editor = require(script.Parent.core.Editor)
local Language = require(script.Parent.core.Language)
local Theme = require(script.Parent.Theme)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset
local font = Enum.Font.Code
local size = 17
local bounds = Vector2.new(1000000, 1000000)
local function measure(text: string): Vector2
	return TextService:GetTextSize(text, size, font, bounds)
end
local charWidth = measure(string.rep("X", 100)).X / 100
local lineHeight = measure("X\nX").Y - measure("X").Y
local gutter = 49
local pad = 12

return function(
	parent: Frame,
	onCursor: (number, number) -> (),
	onChange: (string, Editor.Document) -> ()
)
	local scroll = UI.scroll(parent, "Editor", px(0, 0), UDim2.fromScale(1, 1))
	local backdrop = UI.frame(scroll, "CurrentLine", px(0, 0), px(0, lineHeight), "currentLine")
	local overlay = UI.make("Frame", scroll, { Name = "Highlight", Size = UDim2.fromScale(1, 1) })
	local box: TextBox = UI.make("TextBox", scroll, {
		Name = "Source",
		ClearTextOnFocus = false,
		MultiLine = true,
		Text = "",
		TextSize = size,
		Font = font,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTransparency = 1,
		TextColor3 = "text",
		Position = px(gutter, pad),
		ZIndex = 3,
	})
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
	-- The text of which every view is up to date
	local known = ""
	local rows: { any } = {}
	local completion: Editor.Completion? = nil
	local focused = false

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
						font,
						14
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
						size
					)
					text.RichText = true
					text.TextTruncate = Enum.TextTruncate.None
					local mark =
						UI.frame(overlay, "Diagnostic", px(0, 0), px(3, lineHeight), "error")
					view = { number = number, text = text, mark = mark }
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
				view.text.Size = px(box.Size.X.Offset, lineHeight)
				view.text.Text = Editor.color(row.rich, Theme.syntax)
			elseif view then
				view.number.Visible = false
				view.mark.Visible = false
				view.text.Visible = false
			end
		end
	end

	local function layout()
		local width =
			math.max(scroll.AbsoluteSize.X - gutter - 12, math.ceil(doc.longest * charWidth) + 14)
		local height = (#doc.rows + 1) * lineHeight
		scroll.CanvasSize = px(width + gutter + 4, height + pad * 2)
		box.Size = px(width, height)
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
		local text, cursor = Editor.apply(box.Text, completion, item)
		inserting = true
		box.Text = text
		box:CaptureFocus()
		box.CursorPosition = cursor
		box.SelectionStart = -1
		hide()
		-- After the events of these changes, which can be deferred
		task.defer(function()
			inserting = false
		end)
	end

	local function cursorChanged(showMenu: boolean)
		if loading then
			return
		end
		local cursor = box.CursorPosition
		caret.Visible = focused and cursor > 0 and box.SelectionStart < 1
		backdrop.Visible = focused and cursor > 0
		if not focused or cursor < 1 then
			return
		end
		local index, col = Editor.position(doc, cursor)
		onCursor(index, Editor.column(doc.rows[index], col))
		local x = gutter + measure(string.sub(doc.rows[index].text, 1, col)).X
		local y = pad + (index - 1) * lineHeight
		caret.Position = px(x, y)
		backdrop.Position = px(0, y)
		local frame = scroll.AbsoluteWindowSize
		if frame.X < 1 or frame.Y < 1 then
			return
		end
		local pos = scroll.CanvasPosition
		local sx = math.max(0, math.clamp(pos.X, x - frame.X + 24, x - 10))
		local sy = math.max(0, math.clamp(pos.Y, y - frame.Y + lineHeight + 10, y - 6))
		if pos.X ~= sx or pos.Y ~= sy then
			scroll.CanvasPosition = Vector2.new(sx, sy)
		end
		if not showMenu or inserting then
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
			if y - sy + lineHeight + height < frame.Y
				then y - sy + lineHeight + 2
				else math.max(0, y - sy - height)
		)
		for i, item in options.items do
			local button =
				UI.button(menu, "Suggestion", "", px(4, 4 + (i - 1) * 27), px(214, 27), "flat")
			UI.text(button, "Name", item.name, px(7, 0), px(123, 27), "text", font, 15)
			local kind = UI.text(
				button,
				"Type",
				Language.term(item.kind),
				px(130, 0),
				px(77, 27),
				"muted",
				nil,
				12
			)
			kind.TextXAlignment = Enum.TextXAlignment.Right
			button.MouseButton1Down:Connect(function()
				insert(item)
			end)
		end
		menu.Visible = true
	end

	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		paint()
		hide()
	end)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if loading or box.Text == known then
			return
		end
		known = box.Text
		doc = Editor.scan(known, doc)
		diagnostics = {}
		layout()
		onChange(known, doc)
		cursorChanged(true)
	end)
	box:GetPropertyChangedSignal("CursorPosition"):Connect(function()
		cursorChanged(true)
	end)
	box:GetPropertyChangedSignal("SelectionStart"):Connect(function()
		cursorChanged(false)
	end)
	box.Focused:Connect(function()
		focused = true
		cursorChanged(false)
	end)
	box.FocusLost:Connect(function()
		focused = false
		caret.Visible = false
		backdrop.Visible = false
		-- A click on a suggestion takes the focus before it arrives there.
		task.delay(0.2, function()
			if not focused then
				hide()
			end
		end)
	end)
	box.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Escape then
			hide()
		end
	end)
	return {
		show = function(text: string, data: Editor.Document)
			loading = true
			doc = data
			box.Text = text
			known = box.Text
			diagnostics = {}
			hide()
			backdrop.Visible = false
			scroll.CanvasPosition = Vector2.zero
			layout()
			loading = false
		end,
		symbols = function(items: { Editor.Symbol })
			symbols = items
		end,
		markers = function(items: { [number]: string })
			diagnostics = items
			paint()
		end,
		recolor = paint,
		jump = function(line: number)
			task.defer(function()
				if not box.Parent then
					return
				end
				box:CaptureFocus()
				box.SelectionStart = -1
				box.CursorPosition = doc.offsets[line] or 1
				cursorChanged(false)
				hide()
			end)
		end,
	}
end
