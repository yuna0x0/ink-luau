--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editing = require(script.Parent.core.Editing)
local Language = require(script.Parent.core.Language)
local Search = require(script.Parent.core.Search)
local SearchField = require(script.Parent.core.SearchField)
local Controls = require(script.Parent.Controls)

local SearchBox = {}
export type Lines = {
	text: () -> string,
	height: () -> number,
	set: (string) -> (),
	focus: (boolean?) -> (),
	enter: (InputObject?) -> SearchField.Action,
	remember: () -> (),
	reset: () -> (),
}

-- The lines of a field that are shown before it follows the cursor instead of growing
local SHOWN = 5

-- Enter in a single-line TextBox reports FocusLost. Keep multiline content
-- and the last selection even when Studio clears the native cursor on blur.
function SearchBox.new(
	field: TextBox,
	options: TextButton,
	menu: any,
	resized: () -> (),
	changed: (() -> ())?
): Lines
	local recent: { string } = {}
	local position, draft = 0, ""
	local replacement = changed == nil
	local inset = field:FindFirstChildOfClass("UIPadding") :: UIPadding
	local single = field.Size.Y.Offset
	local height = single
	local first = 0
	local state = SearchField.new()
	local writing = false
	local function count(text: string): number
		local _, breaks = string.gsub(text, "\n", "")
		return breaks
	end
	local function fit()
		local text = field.Text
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
		inset.PaddingTop =
			UDim.new(0, if scrolls then math.floor((single - step) / 2) - first * step else 0)
		local nextHeight = single + (shown - 1) * step
		field.Size = UDim2.new(field.Size.X.Scale, field.Size.X.Offset, 0, nextHeight)
		if nextHeight ~= height then
			height = nextHeight
			resized()
		end
	end
	local function selectText()
		local value = state.value
		field.CursorPosition = value.cursor
		field.SelectionStart = if value.anchor == value.cursor then -1 else value.anchor
	end
	local function track()
		if not writing and field.CursorPosition > 0 and field.Text == state.value.text then
			state.value.cursor = field.CursorPosition
			state.value.anchor = if field.SelectionStart > 0
				then field.SelectionStart
				else field.CursorPosition
			fit()
		end
	end
	local function read()
		local cursor = if field.CursorPosition > 0 then field.CursorPosition else state.value.cursor
		SearchField.change(state, field.Text, cursor, os.clock())
	end
	local function display()
		if field.Text ~= state.value.text then
			writing = true
			field.Text = state.value.text
			if field:IsFocused() then
				selectText()
			end
			writing = false
		end
		fit()
	end
	field:GetPropertyChangedSignal("CursorPosition"):Connect(track)
	field:GetPropertyChangedSignal("SelectionStart"):Connect(track)
	field:GetPropertyChangedSignal("TextSize"):Connect(fit)
	field:GetPropertyChangedSignal("Text"):Connect(function()
		if field.Text == state.value.text then
			return
		end
		local old = state.value
		position = 0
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
	field.FocusLost:Connect(function(enter)
		if not enter then
			local pending = state.before
			SearchField.finish(state)
			if pending and changed then
				changed()
			end
		end
	end)

	local function focus(selectAll: boolean?)
		writing = true
		if selectAll then
			state.value.cursor, state.value.anchor = #state.value.text + 1, 1
		end
		if not field:IsFocused() then
			field:CaptureFocus()
		end
		selectText()
		writing = false
		fit()
	end
	local function set(text: string)
		SearchField.finish(state)
		state.value = { text = text, cursor = #text + 1, anchor = #text + 1 }
		position = 0
		display()
	end
	local function commit()
		display()
		if changed then
			changed()
		end
		focus()
	end
	local function recall(index: number)
		if position == 0 then
			draft = state.value.text
		end
		set(recent[index] or draft)
		position = index
		commit()
	end
	-- Studio can consume arrow keys in a focused TextBox. The menu remains
	-- available there and leaves the native arrows free inside multiline text.
	field.InputBegan:Connect(function(input)
		if
			not field:IsFocused()
			or input:IsModifierKeyDown(Enum.ModifierKey.Shift)
			or string.find(state.value.text, "\n", 1, true)
		then
			return
		end
		if input.KeyCode == Enum.KeyCode.Up then
			local index = position + 1
			if recent[index] == state.value.text then
				index += 1
			end
			if recent[index] then
				recall(index)
			end
		elseif input.KeyCode == Enum.KeyCode.Down and position > 0 then
			recall(position - 1)
		end
	end)
	options.Activated:Connect(function()
		local items: { Controls.Item } = {
			{
				key = "insertBreak",
				label = Language.text("insertBreak") .. "  (Ctrl+Enter)",
				action = function()
					SearchField.finish(state)
					state.value = Editing.replace(state.value, "\n")
					position = 0
					commit()
				end,
			},
		}
		for i, text in recent do
			table.insert(items, {
				key = "recent",
				section = i == 1,
				label = string.gsub(text, "\n", " ↵ "),
				action = function()
					recall(i)
				end,
			})
		end
		menu.show(options.AbsolutePosition + Vector2.new(0, options.AbsoluteSize.Y + 3), items, 330)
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
		remember = function()
			Search.remember(recent, state.value.text)
			position = 0
		end,
		reset = function()
			table.clear(recent)
			draft = ""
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
