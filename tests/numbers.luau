--!strict

-- Compares number formatting, 32-bit arithmetic, the random generator and the
-- order of names with results from .NET. Floats are written as their bits.

local harness = require("./harness")

local bytes = buffer.create(4)

local function fromBits(text: string): number
	if text == "nan" then
		return 0 / 0
	end
	buffer.writeu32(bytes, 0, tonumber(text, 16) :: number)
	return buffer.readf32(bytes, 0)
end

local function bits(value: number): string
	if value ~= value then
		return "nan"
	end
	buffer.writef32(bytes, 0, value)
	return string.format("%08x", buffer.readu32(bytes, 0))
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
			if bits(result) ~= parts[i + 2] then
				error(`operation {i} of {line}: got {bits(result)}`, 0)
			end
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
			bits(Numbers.power(x, y)),
		}
		for i, result in results do
			if result ~= parts[i + 2] then
				error(`operation {i} of {line}: got {result}`, 0)
			end
		end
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
