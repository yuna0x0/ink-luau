--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Compares number formatting, 32-bit arithmetic, the random generator and the
-- order of names with results from .NET. Floats are written as their bits.

local harness = require("./harness")

local bytes = buffer.create(4)

local function fromBits(text: string): number
	if text == "nan" then
		return 0 / 0
	end
	local bits = tonumber(text, 16) :: number
	-- Studio can read subnormals as zero. Decode their significand directly.
	local magnitude = bit32.band(bits, 0x7fffffff)
	if magnitude < 0x00800000 then
		local value = magnitude * 2 ^ -149
		return if bits >= 0x80000000 then -value else value
	end
	buffer.writeu32(bytes, 0, bits)
	return buffer.readf32(bytes, 0)
end

-- Compare without rounding the result a second time. Preserve the sign of zero.
local function checkFloat(actual: number, encoded: string, operation: number, line: string)
	local expected = fromBits(encoded)
	if expected ~= expected and actual ~= actual then
		return
	end
	if actual ~= expected or (expected == 0 and 1 / actual ~= 1 / expected) then
		error(`operation {operation} of {line}: expected {expected}, got {actual}`, 0)
	end
end

-- The outputs that the generator is recorded at
local RANDOM_POSITIONS = { 1, 2, 3, 34, 35, 55, 56, 120 }

return function(modules: any, t: harness.Harness)
	local Numbers, SeededRandom, Text = modules.Numbers, modules.SeededRandom, modules.Text
	local data = require("./data/numbers") :: any

	local function eachLine(name: string, body: (parts: { string }, line: string) -> ())
		t.test(`numbers: {name}`, function()
			for line in string.gmatch(data[name], "[^\n]+") do
				body(string.split(line, " "), line)
			end
		end)
	end

	t.test("numbers: subnormal rounding", function()
		local step = 2 ^ -149
		t.equal(Numbers.toFloat(step), step)
		t.equal(Numbers.toFloat(1.5 * step), 2 * step)
		t.equal(Numbers.toFloat(-2.5 * step), -2 * step)
		t.equal(1 / Numbers.toFloat(-0.5 * step), -math.huge)
		t.equal(Numbers.toFloat(2 ^ -126 - step / 2), 2 ^ -126)
	end)

	eachLine("floats", function(parts)
		local value = fromBits(parts[1])
		t.equal(Numbers.formatFloat(value), parts[2])
		t.equal(Numbers.formatInt(Numbers.floatToInt(value)), parts[3])
	end)

	eachLine("float-operations", function(parts, line)
		local x, y = fromBits(parts[1]), fromBits(parts[2])
		local results = {
			Numbers.toFloat(x + y),
			Numbers.toFloat(x - y),
			Numbers.toFloat(x * y),
			Numbers.toFloat(x / y),
			Numbers.remainderFloats(x, y),
			Numbers.power(x, y),
			Numbers.maxFloats(x, y),
			Numbers.minFloats(x, y),
			Numbers.toFloat(math.floor(x)),
			Numbers.toFloat(math.ceil(x)),
		}
		for i, result in results do
			checkFloat(result, parts[i + 2], i, line)
		end
	end)

	eachLine("int-operations", function(parts, line)
		local x, y = tonumber(parts[1]) :: number, tonumber(parts[2]) :: number
		local function attempt(operation: (number, number) -> number): string
			local ok, result = pcall(operation, x, y)
			return if ok then Numbers.formatInt(result) else "error"
		end
		local results = {
			Numbers.formatInt(Numbers.toInt(x + y)),
			Numbers.formatInt(Numbers.toInt(x - y)),
			Numbers.formatInt(Numbers.multiplyInts(x, y)),
			attempt(Numbers.divideInts),
			attempt(Numbers.remainderInts),
		}
		for i, result in results do
			if result ~= parts[i + 2] then
				error(`operation {i} of {line}: got {result}`, 0)
			end
		end
		checkFloat(Numbers.power(x, y), parts[8], 6, line)
	end)

	eachLine("random", function(parts)
		local generator = SeededRandom.new(tonumber(parts[1]))
		local recorded = 1
		for i = 1, RANDOM_POSITIONS[#RANDOM_POSITIONS] do
			local value = generator:next()
			if RANDOM_POSITIONS[recorded] == i then
				recorded += 1
				t.equal(Numbers.formatInt(value), parts[recorded])
			end
		end
	end)

	t.test("numbers: names", function()
		-- Names with other characters are sorted by code point, after these.
		local names = {}
		for name in string.gmatch(data.names, "[^\n]+") do
			if not string.find(name, "[\128-\255]") then
				table.insert(names, name)
			end
		end
		for i = 2, #names do
			if Text.compareNames(names[i - 1], names[i]) >= 0 then
				error(`{names[i - 1]} has to come before {names[i]}`, 0)
			end
		end
	end)
end
