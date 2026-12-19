--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local TextService = game:GetService("TextService")
local Language = require(script.Parent.core.Language)
local SearchField = require(script.Parent.core.SearchField)
local Controls = require(script.Parent.Controls)
local UI = require(script.Parent.UI)

local SearchBox = {}
export type Lines = {
	text: () -> string,
	height: () -> number,
	set: (string) -> (),
	focus: (boolean?) -> (),
	enter: (InputObject?) -> SearchField.Action,
	remember: (boolean?) -> (),
	historyCount: () -> number,
	clearHistory: () -> (),
	reset: () -> (),
}

-- The lines of a field that are shown before it follows the cursor instead of growing
local SHOWN = 5
local bounds = Vector2.new(1000000, 1000000)

-- Enter in a single-line TextBox reports FocusLost. Keep multiline content
-- and the last selection even when Studio clears the native cursor on blur.
function SearchBox.new(
	field: TextBox,
	options: TextButton,
	menu: any,
	resized: () -> (),
	changed: (() -> ())?,
	keepFocus: ((InputObject?) -> boolean)?
): Lines
	local native, offset = "", 0
	local replacement = changed == nil
	local inset = field:FindFirstChildOfClass("UIPadding") :: UIPadding
	local single = field.Size.Y.Offset
	local height = single
	local first = 0
	local state = SearchField.new()
	local writing = false
	local dragging = false
	local edgeAnchor: number? = nil
	local function count(text: string): number
		local _, breaks = string.gsub(text, "\n", "")
		return breaks
	end
	local function fit()
		local text = state.value.text
		local total = count(text) + 1
		local shown = math.min(total, SHOWN)
		local above = count(string.sub(text, 1, state.value.cursor - 1))
		first = math.clamp(first, math.max(0, above - shown + 1), math.min(above, total - shown))
		local step = field.TextSize
		-- Centered text keeps the look of one line. A longer text starts at the
		-- line that keeps the cursor in view.
		local scrolls = total > shown
		field.TextYAlignment = if scrolls
			then Enum.TextYAlignment.Top
			else Enum.TextYAlignment.Center
		inset.PaddingTop = UDim.new(
			0,
			if scrolls
				then math.floor((single - step) / 2) - (first + (if offset > 0 then 2 else 0)) * step
				else 0
		)
		local nextHeight = single + (shown - 1) * step
		field.Size = UDim2.new(field.Size.X.Scale, field.Size.X.Offset, 0, nextHeight)
		if nextHeight ~= height then
			height = nextHeight
			resized()
		end
	end
	local function selectText()
		local value = state.value
		field.CursorPosition = value.cursor + offset
		field.SelectionStart = if value.anchor == value.cursor then -1 else value.anchor + offset
	end
	local function read()
		if field.Text == native then
			return
		end
		local raw, cursor = field.Text, field.CursorPosition
		if offset > 0 then
			raw, cursor = SearchField.read(state.value.text, raw, cursor)
		end
		SearchField.change(
			state,
			raw,
			if cursor > 0 then cursor else state.value.cursor,
			os.clock()
		)
	end
	local function display()
		native, offset =
			SearchField.input(state.value.text, field:IsFocused() and #state.recent > 0)
		if field.Text ~= native then
			writing = true
			field.Text = native
			if field:IsFocused() then
				selectText()
			elseif field.SelectionStart > 0 then
				-- Removing the history rows can leave a shifted highlight on blur.
				field.SelectionStart = -1
			end
			writing = false
		end
		fit()
	end
	local function commit()
		display()
		if changed then
			changed()
		end
	end
	local function track(released: boolean?)
		local cursor, anchor = field.CursorPosition, field.SelectionStart
		if writing or cursor < 1 or field.Text ~= native or not field:IsFocused() then
			return
		end
		local recalled, adjust =
			SearchField.move(state, offset, cursor, anchor, dragging or released)
		if recalled then
			commit()
		end
		-- Writing either endpoint while pressing past the last character
		-- cancels Studio's drag anchor. Clamp it on release.
		if adjust and not dragging then
			selectText()
		end
		if not dragging and offset == 0 and #state.recent > 0 then
			display()
		else
			fit()
		end
	end
	-- Studio can update the native anchor after the cursor on a Shift+arrow.
	local pendingMove = false
	local function queueMove()
		if not writing and not pendingMove then
			pendingMove = true
			task.defer(function()
				pendingMove = false
				if field.Parent then
					track()
				end
			end)
		end
	end
	field:GetPropertyChangedSignal("CursorPosition"):Connect(queueMove)
	field:GetPropertyChangedSignal("SelectionStart"):Connect(queueMove)
	field:GetPropertyChangedSignal("TextSize"):Connect(fit)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		if field.Text == native then
			return
		end
		local old = state.value
		read()
		display()
		if changed and state.value ~= old then
			-- A temporary query such as "word\n" can match a different row.
			-- Wait for the key before moving the source selection to that row.
			local pending = state.before
			if pending then
				task.delay(SearchField.window, function()
					if changed and state.before == pending and field.Parent then
						SearchField.finish(state)
						changed()
					end
				end)
			else
				changed()
			end
		end
	end)
	-- Studio can hit a blank history row in the padding above or below
	-- the text. Only those presses need pointer placement by hand.
	local function width(text: string): number
		return TextService:GetTextSize(text, field.TextSize, field.Font, bounds).X
	end
	local function nearest(line: string, x: number): number
		return UI.nearest(line, x, width)
	end
	local function point(input: InputObject): number
		local origin = field.AbsolutePosition
		local x = input.Position.X - origin.X - inset.PaddingLeft.Offset
		local y = input.Position.Y - origin.Y - math.floor((single - field.TextSize) / 2)
		local row = math.clamp(math.floor(y / field.TextSize), 0, SHOWN - 1)
		return SearchField.point(state.value.text, first + row, x, nearest)
	end
	local function extend(at: number, anchor: number)
		state.value.cursor, state.value.anchor = at, anchor
		selectText()
	end
	-- Focused can precede InputBegan. Wait for the press before adding
	-- history rows so the first drag into an unfocused field works too.
	field.Focused:Connect(queueMove)
	field.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and #state.recent > 0 then
			dragging = true
			local cursor = field.CursorPosition
			if offset > 0 and cursor > 0 and (cursor <= 2 or cursor >= #native) then
				local at = point(input)
				edgeAnchor = at
				extend(at, at)
			end
		end
	end)
	field.InputChanged:Connect(function(input)
		if edgeAnchor and input.UserInputType == Enum.UserInputType.MouseMovement then
			extend(point(input), edgeAnchor)
		end
	end)
	field.InputEnded:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
			if edgeAnchor then
				extend(point(input), edgeAnchor)
			end
			dragging, edgeAnchor = false, nil
			track(true)
		end
	end)
	field.FocusLost:Connect(function(enter, input)
		dragging, edgeAnchor = false, nil
		if not enter then
			read()
			local pending = state.before
			SearchField.finish(state)
			if not keepFocus or not keepFocus(input) then
				display()
			end
			if pending and changed then
				changed()
			end
		end
	end)

	local function focus(selectAll: boolean?)
		if selectAll then
			state.value.cursor, state.value.anchor = #state.value.text + 1, 1
		end
		if not field:IsFocused() then
			field:CaptureFocus()
		end
		display()
		selectText()
	end
	local function set(text: string)
		SearchField.set(state, text)
		display()
	end
	options.Activated:Connect(function()
		local items: { Controls.Item } = {
			{
				key = "insertBreak",
				label = Language.text("insertBreak") .. "  (Ctrl+Enter)",
				action = function()
					SearchField.finish(state)
					SearchField.insertBreak(state)
					commit()
					focus()
				end,
			},
		}
		for i, text in state.recent do
			table.insert(items, {
				key = "recent",
				section = i == 1,
				label = SearchField.preview(text),
				action = function()
					if SearchField.recall(state, i) then
						commit()
						focus()
					end
				end,
			})
		end
		menu.show(
			options.AbsolutePosition + Vector2.new(0, options.AbsoluteSize.Y + 3),
			items,
			330,
			options
		)
	end)
	return {
		text = function(): string
			return state.value.text
		end,
		height = function(): number
			return height
		end,
		set = set,
		focus = focus,
		remember = function(closing)
			SearchField.remember(state, closing)
			display()
		end,
		historyCount = function()
			return #state.recent
		end,
		clearHistory = function()
			SearchField.clearHistory(state)
			display()
		end,
		reset = function()
			SearchField.clearHistory(state)
			set("")
		end,
		enter = function(input: InputObject?): SearchField.Action
			local modified, shifted = false, false
			if input then
				for _, key in { Enum.ModifierKey.Alt, Enum.ModifierKey.Ctrl, Enum.ModifierKey.Meta } do
					modified = modified or input:IsModifierKeyDown(key)
				end
				shifted = input:IsModifierKeyDown(Enum.ModifierKey.Shift)
			end
			-- Read a deferred text edit before deciding what Enter means.
			local old = state.before or state.value
			read()
			local action = SearchField.enter(state, replacement, shifted, modified, os.clock())
			display()
			if changed and state.value ~= old then
				changed()
			end
			focus()
			return action
		end,
	}
end

return SearchBox
