--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Read the bytes of a text file as the official compiler does through .NET:
-- a byte order mark selects UTF-8, UTF-16 or UTF-32, and a file without one
-- is UTF-8. The result is UTF-8 without the mark. Bytes that are not valid in
-- the encoding give nil. .NET replaces them with U+FFFD instead, which
-- changes the story text without a message.
local Encoding = {}

local function wide(bytes: string, start: number, size: number, little: boolean): string?
	if (#bytes - start + 1) % size ~= 0 then
		return nil
	end
	local out: { string } = {}
	local high: number? = nil
	for i = start, #bytes, size do
		local unit = 0
		for k = 0, size - 1 do
			local byte = string.byte(bytes, if little then i + size - 1 - k else i + k)
			unit = unit * 256 + byte
		end
		local point: number? = unit
		if size == 2 then
			-- Two surrogates make one character above U+FFFF.
			if high then
				if unit < 0xDC00 or unit > 0xDFFF then
					return nil
				end
				point = 0x10000 + (high - 0xD800) * 0x400 + (unit - 0xDC00)
				high = nil
			elseif unit >= 0xD800 and unit <= 0xDBFF then
				high = unit
				point = nil
			end
		end
		if point then
			if point > 0x10FFFF or (point >= 0xD800 and point <= 0xDFFF) then
				return nil
			end
			table.insert(out, utf8.char(point))
		end
	end
	if high then
		return nil
	end
	return table.concat(out)
end

-- The text of a file as UTF-8, or nil when its bytes do not fit its encoding.
function Encoding.decode(bytes: string): string?
	local a, b, c, d = string.byte(bytes, 1, 4)
	local text: string? = bytes
	if a == 0xEF and b == 0xBB and c == 0xBF then
		text = string.sub(bytes, 4)
	elseif a == 0xFF and b == 0xFE and c == 0 and d == 0 then
		text = wide(bytes, 5, 4, true)
	elseif a == 0 and b == 0 and c == 0xFE and d == 0xFF then
		text = wide(bytes, 5, 4, false)
	elseif a == 0xFF and b == 0xFE then
		text = wide(bytes, 3, 2, true)
	elseif a == 0xFE and b == 0xFF then
		text = wide(bytes, 3, 2, false)
	end
	if not text or not utf8.len(text) then
		return nil
	end
	return text
end

return Encoding
