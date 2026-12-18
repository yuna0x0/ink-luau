--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Where ink depends on .NET strings being sequences of UTF-16 units, or on
-- the .NET string order, the same answers are worked out from UTF-8 here.

local Text = {}

-- string.Length
function Text.utf16Length(text: string): number
	if not string.find(text, "[\128-\255]") then
		return #text
	end
	local length = 0
	for _, codepoint in utf8.codes(text) do
		length += if codepoint >= 0x10000 then 2 else 1
	end
	return length
end

-- The sum of all UTF-16 units, which ink uses as a hash.
function Text.utf16Sum(text: string): number
	local sum = 0
	for _, codepoint in utf8.codes(text) do
		if codepoint >= 0x10000 then
			local offset = codepoint - 0x10000
			sum += 0xD800 + offset // 0x400 + 0xDC00 + offset % 0x400
		else
			sum += codepoint
		end
	end
	return sum
end

local function primaryWeight(codepoint: number): number
	if codepoint == 95 then -- underscore
		return 1
	elseif codepoint >= 48 and codepoint <= 57 then -- digits
		return codepoint
	elseif codepoint >= 65 and codepoint <= 90 then -- A to Z, weighted as a to z
		return codepoint + 32
	elseif codepoint < 128 then
		return codepoint
	end
	return codepoint + 128
end

-- string.CompareTo for ink identifiers. The order is that of the Unicode root
-- collation for ASCII names: underscores, digits, then letters, where case only
-- decides between names that are otherwise equal. Other characters are ordered
-- by code point after all ASCII ones.
function Text.compareNames(left: string, right: string): number
	if left == right then
		return 0
	end
	local a = { utf8.codepoint(left, 1, -1) }
	local b = { utf8.codepoint(right, 1, -1) }

	for i = 1, math.min(#a, #b) do
		local difference = primaryWeight(a[i]) - primaryWeight(b[i])
		if difference ~= 0 then
			return difference
		end
	end
	if #a ~= #b then
		return #a - #b
	end
	for i = 1, #a do
		if a[i] ~= b[i] then
			-- Equal apart from case: lower case, the higher code point, is first.
			return b[i] - a[i]
		end
	end
	return 0
end

-- Removes spaces and tabs from both ends.
function Text.trim(text: string): string
	local start = string.find(text, "[^ \t]")
	return if start then string.match(text, "^.*[^ \t]", start) :: string else ""
end

return Text
