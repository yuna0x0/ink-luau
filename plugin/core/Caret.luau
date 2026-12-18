--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editor = require("./Editor")
local Editing = require("./Editing")
local Caret = {}

-- A focused Studio TextBox consumes arrow keys. Give it a row above and below
-- the source so even an Up on line one produces an observable cursor change.
-- A second trailing newline keeps End on the last source line distinct from Down.
function Caret.input(text: string): string
	return "\n" .. text .. "\n\n"
end

-- Translate the native selection to source bytes, including Select All and reverse drags.
function Caret.range(length: number, cursor: number, anchor: number): (number, number)
	local at = math.clamp(cursor - 1, 1, length + 1)
	return at, if anchor > 0 then math.clamp(anchor - 1, 1, length + 1) else at
end

-- Moving the native caret before a drag reaches the text cancels its anchor.
-- Correct the hidden rows once the selection has content or the mouse is up.
function Caret.needsSync(
	state: Editing.State,
	cursor: number,
	anchor: number,
	dragging: boolean
): boolean
	if dragging and state.cursor == state.anchor then
		return false
	end
	return cursor ~= state.cursor + 1 or (anchor > 0 and anchor ~= state.anchor + 1)
end

-- Backspace at the start and Delete at the end can remove an outside newline.
-- Distinguish those edits from deleting a real empty line by the native cursor.
function Caret.read(previous: string, raw: string, cursor: number): string
	if cursor == 1 and raw == previous .. "\n\n" then
		return previous
	end
	if cursor == #previous + 2 and (raw == "\n" .. previous .. "\n" or raw == "\n" .. previous) then
		return previous
	end
	if #raw >= 3 and string.byte(raw, 1) == 10 and string.sub(raw, -2) == "\n\n" then
		return string.sub(raw, 2, -3)
	end
	-- A whole-field replacement can arrive without either outside row.
	return raw
end

-- A vertical move keeps the preferred screen x through short lines. Horizontal
-- movement, selection collapse and direct document jumps start a new run.
function Caret.move(
	doc: Editor.Document,
	before: Editing.State,
	cursor: number,
	anchor: number,
	goal: number?,
	width: (string) -> number,
	nearest: (string, number) -> number
): (number, number, number?)
	local last = #before.text + 1
	local at, start = Caret.range(last - 1, cursor, anchor)
	local extending = anchor > 0
	local from = before.cursor
	if not extending and before.anchor ~= from then
		local low, high = Editing.range(before)
		if at >= low and at <= high then
			return at, at, nil
		end
		from = if at < low then low else high
		goal = nil
	end
	local row, col = Editor.position(doc, from)
	local target, offset = Editor.position(doc, at)
	local current = doc.rows[row].text
	local line = doc.rows[target].text
	if cursor == 1 or cursor > last + 1 then
		if row == target and cursor <= last + 2 and (not extending or start == before.anchor) then
			goal = goal or width(string.sub(current, 1, col))
		else
			goal = nil
		end
		return at, start, goal
	end
	if math.abs(target - row) ~= 1 then
		return at, start, nil
	end
	-- Crossing a newline with Left, Right or a word shortcut can also
	-- change rows. Keep the native destination when the columns disagree.
	if (col == 0 and offset > 0) or (col > 0 and offset == 0 and #line > 0) then
		return at, start, nil
	end
	if
		offset ~= math.min(col, #line)
		and not string.find(current, "[^ -~]")
		and not string.find(line, "[^ -~]")
	then
		return at, start, nil
	end
	goal = goal or width(string.sub(current, 1, col))
	local nextCursor = doc.offsets[target] + nearest(line, goal)
	return nextCursor, if extending then start else nextCursor, goal
end

return Caret
