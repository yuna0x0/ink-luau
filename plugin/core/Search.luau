--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editing = require("./Editing")
local Search = {}

-- Byte offsets for a single literal query, in source order. Luau folds ASCII
-- without changing the offsets of non-ASCII bytes or the original source.
function Search.matches(
	text: string,
	query: string,
	exact: boolean,
	whole: boolean,
	interior: { [number]: boolean }?
): { number }
	local hits: { number } = {}
	if query == "" then
		return hits
	end
	if not exact then
		text, query = string.lower(text), string.lower(query)
	end
	local at = 1
	while true do
		local a, b = string.find(text, query, at, true)
		if not a or not b then
			break
		end
		local split = interior and (interior[a] or interior[b + 1])
		local partialWord = whole
			and (
				string.find(string.sub(text, a - 1, a - 1), "[%w_\128-\255]")
				or string.find(string.sub(text, b + 1, b + 1), "[%w_\128-\255]")
			)
		if split or partialWord then
			at = a + 1
		else
			table.insert(hits, a)
			at = b + 1
		end
	end
	return hits
end

-- Index of the first hit at or beyond a byte position. One past the end if absent.
function Search.lowerBound(hits: { number }, pos: number): number
	local lo, hi = 1, #hits + 1
	while lo < hi do
		local mid = math.floor((lo + hi) / 2)
		if hits[mid] < pos then
			lo = mid + 1
		else
			hi = mid
		end
	end
	return lo
end

-- Locate an exact selection or advance from the insertion point, wrapping once.
function Search.index(hits: { number }, size: number, s: Editing.State, step: number): number?
	if #hits == 0 then
		return nil
	end
	local a, b = Editing.range(s)
	local i = Search.lowerBound(hits, a)
	if hits[i] == a and b - a == size then
		i += step
	elseif step < 0 then
		i -= 1
	elseif step > 0 then
		i = Search.lowerBound(hits, b)
	end
	return (i - 1) % #hits + 1
end

-- Replace a precomputed set in a single history step, preserving all other bytes.
function Search.replaceAll(
	s: Editing.State,
	hits: { number },
	size: number,
	value: string
): Editing.State
	if #hits == 0 then
		return s
	end
	local parts = {}
	local from = 1
	for _, a in hits do
		table.insert(parts, string.sub(s.text, from, a - 1))
		table.insert(parts, value)
		from = a + size
	end
	table.insert(parts, string.sub(s.text, from))
	return { text = table.concat(parts), anchor = hits[1], cursor = hits[1] + #value }
end

return Search
