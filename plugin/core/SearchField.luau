--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editing = require("./Editing")
local SearchField = {}

-- Studio can send the character and the Enter report of one key in either order.
-- Only consecutive events in this interval can belong to the same press.
SearchField.window = 0.25

export type Field = {
	value: Editing.State,
	before: Editing.State?,
	expires: number,
	recent: { string },
	position: number,
	draft: Editing.State?,
	cleared: boolean,
}

export type Action = "next" | "previous" | "replace" | "newline"

-- Start with an empty field and no pending key or character.
function SearchField.new(): Field
	return {
		value = Editing.new("").now,
		before = nil,
		expires = -math.huge,
		recent = {},
		position = 0,
		draft = nil,
		cleared = false,
	}
end

-- A focus change or a different edit ends the current press.
function SearchField.finish(field: Field)
	field.before = nil
	field.expires = -math.huge
end

-- Set a new draft without keeping a previous history position.
function SearchField.set(field: Field, text: string)
	SearchField.finish(field)
	field.position, field.draft = 0, nil
	if field.value.text ~= text then
		field.cleared = false
	end
	field.value = { text = text, cursor = #text + 1, anchor = #text + 1 }
end

-- Keep menu previews on one line. Escape literal backslashes so typed
-- escape sequences remain distinct from line breaks and tabs.
local escapes = { ["\\"] = "\\\\", ["\n"] = " \\n ", ["\r"] = " \\r ", ["\t"] = " \\t " }
function SearchField.preview(text: string): string
	return (string.gsub(text, "[\\\n\r\t]", escapes))
end

-- Closing Find after clearing history must not put the visible query back.
function SearchField.remember(field: Field, closing: boolean?)
	field.position, field.draft = 0, nil
	local text, recent = field.value.text, field.recent
	if (closing and field.cleared) or text == "" or #text > 4096 then
		return
	end
	field.cleared = false
	local i = table.find(recent, text)
	if i then
		table.remove(recent, i)
	end
	table.insert(recent, 1, text)
	if #recent > 20 then
		table.remove(recent)
	end
end

-- Forget the list and the suspended draft without editing the current value.
function SearchField.clearHistory(field: Field)
	table.clear(field.recent)
	field.position, field.draft, field.cleared = 0, nil, true
end

-- Both the menu and the arrow keys return to the same draft at position zero.
function SearchField.recall(field: Field, index: number): boolean
	local entry = field.recent[index]
	if index == 0 and field.draft then
		SearchField.finish(field)
		field.value = field.draft
		field.draft = nil
	elseif entry then
		if field.position == 0 then
			field.draft = field.value
		end
		SearchField.finish(field)
		field.value = { text = entry, cursor = #entry + 1, anchor = #entry + 1 }
	else
		return false
	end
	field.position = index
	return true
end

-- Use the line containing the caret before the move, including empty edge lines.
function SearchField.navigate(field: Field, up: boolean): boolean
	local value = field.value
	if up then
		local first = string.find(value.text, "\n", 1, true)
		if first and value.cursor > first then
			return false
		end
		local index = field.position + 1
		if field.recent[index] == value.text then
			index += 1
		end
		return SearchField.recall(field, index)
	end
	if field.position == 0 or string.find(value.text, "\n", value.cursor, true) then
		return false
	end
	local index = field.position - 1
	if index == 1 and field.draft and field.recent[1] == field.draft.text then
		index = 0
	end
	return SearchField.recall(field, index)
end

-- A focused Studio TextBox consumes arrow keys. Like the source editor, give
-- it blank rows to move into. A zero-width space at each end distinguishes
-- Left and Right from vertical moves. The outer rows catch Home and End.
local prefix, suffix = "\n\n\u{200b}", "\u{200b}\n\n"

-- Return the native text and the offset of the first editable byte.
function SearchField.input(text: string, wrapped: boolean): (string, number)
	if wrapped then
		return prefix .. text .. suffix, #prefix
	end
	return text, 0
end

-- Map a press in vertical padding to the nearest character on a visible line.
function SearchField.point(
	text: string,
	row: number,
	x: number,
	nearest: (string, number) -> number
): number
	local start = 1
	for _ = 1, row do
		local stop = string.find(text, "\n", start, true)
		if not stop then
			break
		end
		start = stop + 1
	end
	local stop = string.find(text, "\n", start, true) or #text + 1
	return start + nearest(string.sub(text, start, stop - 1), x)
end

-- Only an unextended keyboard move into the adjacent blank row can recall history.
-- Horizontal movement, Home, End and Select All stay in the current text.
function SearchField.move(
	field: Field,
	offset: number,
	cursor: number,
	anchor: number,
	pointer: boolean?
): (boolean, boolean)
	local value = field.value
	local limit = #value.text + 1
	if
		not pointer
		and offset > 0
		and anchor < 1
		and (cursor == 2 or cursor == #value.text + offset + #suffix)
	then
		return SearchField.navigate(field, cursor == 2), true
	end
	local at = math.clamp(cursor - offset, 1, limit)
	local start = if anchor > 0 then math.clamp(anchor - offset, 1, limit) else at
	value.cursor, value.anchor = at, start
	return false, cursor ~= at + offset or (anchor > 0 and anchor ~= start + offset)
end

-- Strip the outside rows before interpreting an edit, including Ctrl+A paste.
function SearchField.read(previous: string, raw: string, cursor: number): (string, number)
	if string.sub(raw, 1, #prefix) == prefix and string.sub(raw, -#suffix) == suffix then
		return string.sub(raw, #prefix + 1, -#suffix - 1), cursor - #prefix
	end
	if raw == "\n\n" .. previous .. suffix then
		return previous, 1
	end
	if raw == prefix .. previous .. "\n\n" then
		return previous, #previous + 1
	end
	return raw, cursor
end

-- Read the live TextBox value. The caller writes value.text back after this
-- returns, so both immediate and deferred notifications of that write are inert.
function SearchField.change(field: Field, raw: string, cursor: number, now: number)
	local old = field.value
	if raw == old.text then
		return
	end
	local text = Editing.breaks(raw)
	local at: number? = nil
	-- A typed CR before an existing LF is an insertion, unlike a pasted CRLF.
	-- Use the selection when known, including one that spans several lines.
	if string.find(raw, "[\r\n]") then
		local first, last = Editing.range(old)
		local size = #raw - #old.text + last - first
		local inserted = string.sub(raw, first, first + size - 1)
		if
			(inserted == "\r" or inserted == "\n" or inserted == "\r\n")
			and Editing.replace(old, inserted).text == raw
		then
			at = first
			text = Editing.replace(old, "\n").text
		else
			at = Editing.typedBreak(text, old.text)
			-- Studio can move the native caret before it changes Text. The
			-- insertion point then gives the original caret for Shift+Enter.
			if at and old.cursor == old.anchor then
				old.cursor, old.anchor = at, at
			end
		end
	end
	local late = at ~= nil and not field.before and now < field.expires
	SearchField.finish(field)
	if late then
		-- The key already moved to a match or inserted the requested break.
		return
	end
	if at then
		field.before = old
		field.expires = now + SearchField.window
		cursor = at + 1
	else
		cursor = math.clamp(Editing.shift(raw, cursor), 1, #text + 1)
	end
	field.position, field.draft, field.cleared = 0, nil, false
	field.value = { text = text, cursor = cursor, anchor = cursor }
end

-- Keep inserted line breaks in the draft when browsing starts again.
function SearchField.insertBreak(field: Field)
	field.value = Editing.replace(field.value, "\n")
	field.position, field.draft, field.cleared = 0, nil, false
end

-- The key decides the command. A paired character may arrive on either side
-- of any Enter press, even when the key is an unmodified Return.
function SearchField.enter(
	field: Field,
	replacement: boolean,
	shift: boolean,
	modified: boolean,
	now: number
): Action
	local typed = if now < field.expires then field.before else nil
	SearchField.finish(field)
	if not typed then
		field.expires = now + SearchField.window
	end
	if modified or (replacement and shift) then
		if not typed then
			SearchField.insertBreak(field)
		end
		return "newline"
	end
	if typed then
		field.value = typed
	end
	if replacement then
		return "replace"
	end
	return if shift then "previous" else "next"
end

return SearchField
