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
}

export type Action = "next" | "previous" | "replace" | "newline"

-- Start with an empty field and no pending key or character.
function SearchField.new(): Field
	return { value = Editing.new("").now, before = nil, expires = -math.huge }
end

-- A focus change or a different edit ends the current press.
function SearchField.finish(field: Field)
	field.before = nil
	field.expires = -math.huge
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
	field.value = { text = text, cursor = cursor, anchor = cursor }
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
			field.value = Editing.replace(field.value, "\n")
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
