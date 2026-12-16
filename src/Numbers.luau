--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- ink stores numbers as .NET 32-bit integers and 32-bit floats. Luau numbers
-- are 64-bit floats, so every arithmetic result is brought back to one of the
-- two types here. Both types are plain Luau numbers. The caller has to track
-- which one a number is.

local Numbers = {}

local MAX_INT = 2147483647
local MIN_INT = -2147483648

Numbers.MAX_INT = MAX_INT
Numbers.MIN_INT = MIN_INT

-- Wraps a whole number around like unchecked 32-bit arithmetic. The result is
-- never negative zero. Exact for inputs below 2^53.
local function toInt(value: number): number
	return (value + 2147483648) % 4294967296 - 2147483648
end
Numbers.toInt = toInt

function Numbers.multiplyInts(left: number, right: number): number
	local a, b = left % 4294967296, right % 4294967296
	local aLow, bLow = a % 65536, b % 65536
	local aHigh, bHigh = (a - aLow) / 65536, (b - bLow) / 65536
	local middle = (aHigh * bLow + aLow * bHigh) % 65536
	return toInt(middle * 65536 + aLow * bLow)
end

-- Integer division truncates towards zero, and fails where .NET throws.
function Numbers.divideInts(left: number, right: number): number
	if right == 0 then
		error("Attempted to divide by zero.", 0)
	elseif right == -1 and left == MIN_INT then
		error("Arithmetic operation resulted in an overflow.", 0)
	end
	return toInt((math.modf(left / right)))
end

-- The remainder has the sign of the left operand.
function Numbers.remainderInts(left: number, right: number): number
	if right == 0 then
		error("Attempted to divide by zero.", 0)
	elseif right == -1 and left == MIN_INT then
		error("Arithmetic operation resulted in an overflow.", 0)
	end
	return toInt(math.fmod(left, right))
end

local scratch = buffer.create(4)
local MIN_NORMAL = 2 ^ -126
local SUBNORMAL_STEP = 2 ^ -149

-- Rounds to the nearest 32-bit float.
local function toFloat(value: number): number
	-- Some hosts flush subnormal floats to zero in buffer operations. In this
	-- range the spacing is constant, so round in units of 2^-149, ties to even.
	if value ~= 0 and math.abs(value) < MIN_NORMAL then
		local units, fraction = math.modf(math.abs(value) / SUBNORMAL_STEP)
		if fraction > 0.5 or (fraction == 0.5 and units % 2 == 1) then
			units += 1
		end
		local rounded = units * SUBNORMAL_STEP
		return if value < 0 then -rounded else rounded
	end
	buffer.writef32(scratch, 0, value)
	return buffer.readf32(scratch, 0)
end
Numbers.toFloat = toFloat

-- (int)someFloat: truncates, and saturates when the value does not fit.
function Numbers.floatToInt(value: number): number
	if value ~= value then
		return 0
	elseif value >= MAX_INT then
		return MAX_INT
	elseif value <= MIN_INT then
		return MIN_INT
	end
	return toInt((math.modf(value)))
end

function Numbers.remainderFloats(left: number, right: number): number
	return toFloat(math.fmod(left, right))
end

function Numbers.power(base: number, exponent: number): number
	return toFloat(base ^ exponent)
end

-- Math.Max and Math.Min return NaN when either side is NaN.
function Numbers.maxFloats(left: number, right: number): number
	if left ~= left or right ~= right then
		return 0 / 0
	elseif left == right then
		-- 0 is larger than -0.
		return if 1 / left < 0 then right else left
	end
	return if left > right then left else right
end

function Numbers.minFloats(left: number, right: number): number
	if left ~= left or right ~= right then
		return 0 / 0
	elseif left == right then
		return if 1 / left < 0 then left else right
	end
	return if left < right then left else right
end

function Numbers.formatInt(value: number): string
	return string.format("%d", value)
end

-- float.ToString(CultureInfo.InvariantCulture): the fewest digits that read
-- back as the same 32-bit float, in scientific notation below 0.0001 and from
-- 1E+09 upwards.
function Numbers.formatFloat(value: number): string
	if value ~= value then
		return "NaN"
	elseif value == math.huge then
		return "Infinity"
	elseif value == -math.huge then
		return "-Infinity"
	elseif value == 0 then
		return if 1 / value < 0 then "-0" else "0"
	end

	local sign = if value < 0 then "-" else ""
	local magnitude = math.abs(value)

	-- The gap to the next float is twice as wide above a power of two as below
	-- it, so there the shortest text can be one step above the rounded one.
	local isPowerOfTwo = math.frexp(magnitude) == 0.5

	local digits, exponent = "", 0
	for precision = 0, 8 do
		local text = string.format(`%.{precision}e`, magnitude)
		if isPowerOfTwo and precision < 8 and toFloat(tonumber(text) :: number) ~= magnitude then
			local step = 10 ^ (math.floor(math.log10(magnitude)) - precision)
			text = string.format(`%.{precision}e`, (tonumber(text) :: number) + step)
		end
		if precision == 8 or toFloat(tonumber(text) :: number) == magnitude then
			local whole, fraction, power = string.match(text, "^(%d)%.?(%d*)e([+-]%d+)$")
			digits = (whole :: string) .. (fraction :: string)
			exponent = tonumber(power) :: number
			break
		end
	end
	digits = string.match(digits, "^(%d-)0*$") :: string

	if exponent >= 9 or exponent < -4 then
		local fraction = string.sub(digits, 2)
		return string.format(
			"%s%s%sE%s%02d",
			sign,
			string.sub(digits, 1, 1),
			if fraction == "" then "" else "." .. fraction,
			if exponent < 0 then "-" else "+",
			math.abs(exponent)
		)
	elseif exponent < 0 then
		return sign .. "0." .. string.rep("0", -exponent - 1) .. digits
	end

	local wholeDigits = exponent + 1
	if #digits <= wholeDigits then
		return sign .. digits .. string.rep("0", wholeDigits - #digits)
	end
	return sign .. string.sub(digits, 1, wholeDigits) .. "." .. string.sub(digits, wholeDigits + 1)
end

return Numbers
