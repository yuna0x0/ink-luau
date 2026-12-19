--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The editor and TextBox count bytes from one. The end of a selection is exclusive.
export type State = { text: string, cursor: number, anchor: number }
export type History = { now: State, past: { State }, future: { State }, typing: number? }

local Editing = {}

-- A new document has its own undo stack, including the selection at each step.
function Editing.new(text: string): History
	return { now = { text = text, cursor = 1, anchor = 1 }, past = {}, future = {} }
end

-- Source text keeps one "\n" between lines. A Windows line ending and a lone
-- carriage return each become one. Studio draws a carriage return as a line
-- break inside a row, so one left in the text misplaces everything after it.
function Editing.breaks(text: string): string
	if not string.find(text, "\r", 1, true) then
		return text
	end
	return (string.gsub(text, "\r\n?", "\n"))
end

-- Where a one-based byte position of the given text is after Editing.breaks.
function Editing.shift(text: string, pos: number): number
	if pos < 1 then
		return pos
	end
	local _, pairs = string.gsub(string.sub(text, 1, pos - 1), "\r\n", "")
	return pos - pairs
end

-- Where the text is the old text with one line break typed, at the cursor or
-- over a selection that held no line break. Both texts use "\n". Nil for any
-- other change, such as a paste of several lines or a deletion.
function Editing.typedBreak(text: string, old: string): number?
	local at = 1
	while at <= #old and string.byte(text, at) == string.byte(old, at) do
		at += 1
	end
	if string.byte(text, at) ~= 10 then
		return nil
	end
	local cut = #old - (#text - at)
	if cut < at - 1 or string.sub(text, at + 1) ~= string.sub(old, cut + 1) then
		return nil
	end
	if string.find(string.sub(old, at, cut), "\n", 1, true) then
		return nil
	end
	return at
end

-- Store a native selection, including the direction in which it was made.
function Editing.selectRange(history: History, cursor: number, anchor: number)
	local now = history.now
	if cursor < 1 then
		return
	end
	now.cursor = math.min(cursor, #now.text + 1)
	now.anchor = if anchor < 1 then now.cursor else math.min(anchor, #now.text + 1)
end

-- The endpoints of a forward or backward selection in source order.
function Editing.range(state: State): (number, number)
	return math.min(state.anchor, state.cursor), math.max(state.anchor, state.cursor)
end

-- Selected bytes, including any line breaks.
function Editing.selected(state: State): string
	local a, b = Editing.range(state)
	return string.sub(state.text, a, b - 1)
end

-- Record a single command. Coalesce adjacent native keystrokes, never a paste or a replacement.
function Editing.record(h: History, state: State, time: number?)
	local prev = h.now
	if prev.text == state.text then
		h.now = state
		h.typing = nil
		return
	end
	local delta = #state.text - #prev.text
	local typed = time
		and prev.anchor == prev.cursor
		and state.anchor == state.cursor
		and delta > 0
		and delta <= 4
		and state.cursor == prev.cursor + delta
		and utf8.len(string.sub(state.text, prev.cursor, state.cursor - 1)) == 1
		and string.sub(state.text, prev.cursor, state.cursor - 1) ~= "\n"
	if not (typed and time and h.typing and time - h.typing < 0.65) then
		table.insert(h.past, prev)
		local limit = math.clamp(math.floor(4000000 / math.max(1, #prev.text)), 2, 120)
		while #h.past > limit do
			table.remove(h.past, 1)
		end
	end
	h.typing = if typed then time else nil
	table.clear(h.future)
	h.now = state
end

-- Move one command in the requested direction.
function Editing.undo(h: History, redo: boolean)
	local from, to = h.past, h.future
	if redo then
		from, to = to, from
	end
	local step = table.remove(from)
	if step then
		table.insert(to, h.now)
		h.now = step
	end
	h.typing = nil
end

-- Substitute the selection and put the caret after the inserted text.
function Editing.replace(s: State, value: string): State
	local a, b = Editing.range(s)
	local finish = a + #value
	return {
		text = string.sub(s.text, 1, a - 1) .. value .. string.sub(s.text, b),
		cursor = finish,
		anchor = finish,
	}
end

-- Apply a command to complete lines. A selection ending at column one excludes that line.
function Editing.lines(s: State, command: string): State
	local a, b = Editing.range(s)
	local start = (string.match(string.sub(s.text, 1, a - 1), "^.*\n()") :: number?) or 1
	local last = if b > a then b - 1 else b
	local finish = string.find(s.text, "\n", last, true) or #s.text + 1
	local block = string.sub(s.text, start, finish - 1)
	if command == "duplicateLines" then
		local offset = #block + 1
		return {
			text = string.sub(s.text, 1, finish - 1) .. "\n" .. block .. string.sub(s.text, finish),
			cursor = math.min(s.cursor, finish) + offset,
			anchor = math.min(s.anchor, finish) + offset,
		}
	end
	local lines = string.split(block, "\n")
	local remove = true
	for _, line in lines do
		if string.find(line, "%S") and not string.match(line, "^%s*//") then
			remove = false
		end
	end
	for i, line in lines do
		if command == "indent" then
			lines[i] = "    " .. line
		elseif command == "outdent" then
			lines[i] = string.gsub(string.gsub(line, "^\t", "    "), "^ ? ? ? ?", "", 1)
		elseif string.find(line, "%S") then
			lines[i] = if remove
				then string.gsub(line, "^(%s*)// ?", "%1")
				else string.gsub(line, "^(%s*)", "%1// ")
		end
	end
	local replacement = table.concat(lines, "\n")
	return {
		text = string.sub(s.text, 1, start - 1) .. replacement .. string.sub(s.text, finish),
		anchor = start,
		cursor = start + #replacement,
	}
end

return Editing
