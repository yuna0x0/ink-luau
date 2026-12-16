--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Reads and writes the JSON of compiled stories and saved states. Whole and
-- fractional numbers are different types in ink, and the order of keys matters,
-- so a general JSON library cannot be used here.

local Numbers = require("./Numbers")
local OrderedMap = require("./OrderedMap")

export type JsonObject = OrderedMap.OrderedMap<string, any>

-- A number written with a fraction or an exponent.
export type JsonFloat = { float: number }

local SimpleJson = {}

local NULL = table.freeze({}) :: {}
SimpleJson.NULL = NULL

function SimpleJson.isObject(token: any): boolean
	return type(token) == "table" and token.keys ~= nil
end

function SimpleJson.isArray(token: any): boolean
	return type(token) == "table" and token ~= NULL and token.keys == nil and token.float == nil
end

local ESCAPES: { [string]: string } = {
	['"'] = '"',
	["\\"] = "\\",
	["/"] = "/",
	["n"] = "\n",
	["t"] = "\t",
	-- Other control characters are dropped.
	["r"] = "",
	["b"] = "",
	["f"] = "",
}

local function expected(what: string, offset: number): never
	error(`Expected {what} at offset {offset - 1}`, 0)
end

local function skipWhitespace(text: string, offset: number): number
	return string.find(text, "[^ \t\r\n]", offset) or #text + 1
end

local function readHexUnit(text: string, offset: number): number
	local digits = string.match(text, "^%x%x%x%x", offset)
	if digits == nil then
		error(`Invalid Unicode escape character at offset {offset - 3}`, 0)
	end
	return tonumber(digits, 16) :: number
end

-- `offset` is the position of the opening quote.
local function readString(text: string, offset: number): (string, number)
	if string.byte(text, offset) ~= 34 then
		expected('"', offset)
	end
	local start = offset + 1
	local parts: { string } = {}

	while true do
		local stop = string.find(text, '["\\]', start)
		if stop == nil then
			error("Unexpected EOF while reading string", 0)
		end
		if string.byte(text, stop) == 34 then
			local rest = string.sub(text, start, stop - 1)
			if #parts == 0 then
				return rest, stop + 1
			end
			table.insert(parts, rest)
			return table.concat(parts), stop + 1
		end

		table.insert(parts, string.sub(text, start, stop - 1))

		local escape = string.sub(text, stop + 1, stop + 1)
		start = stop + 2
		if escape == "u" then
			local unit = readHexUnit(text, start)
			start += 4
			if unit >= 0xD800 and unit <= 0xDFFF then
				-- A character outside the basic plane is written as two units.
				local low = string.match(text, "^\\u(%x%x%x%x)", start)
				local lowUnit = if low then tonumber(low, 16) :: number else 0
				if unit <= 0xDBFF and lowUnit >= 0xDC00 and lowUnit <= 0xDFFF then
					unit = 0x10000 + (unit - 0xD800) * 0x400 + (lowUnit - 0xDC00)
					start += 6
				else
					unit = 0xFFFD
				end
			end
			table.insert(parts, utf8.char(unit))
		else
			local character = ESCAPES[escape]
			if character == nil then
				error(`Invalid Unicode escape character at offset {stop - 1}`, 0)
			end
			table.insert(parts, character)
		end
	end
end

local readValue: (text: string, offset: number) -> (any, number)

local function readObject(text: string, offset: number): (JsonObject, number)
	local object: JsonObject = OrderedMap.new() :: any
	offset = skipWhitespace(text, offset + 1)
	if string.byte(text, offset) == 125 then
		return object, offset + 1
	end
	while true do
		local key, value
		key, offset = readString(text, skipWhitespace(text, offset))
		offset = skipWhitespace(text, offset)
		if string.byte(text, offset) ~= 58 then
			expected(":", offset)
		end
		value, offset = readValue(text, skipWhitespace(text, offset + 1))
		if value == NULL then
			expected("dictionary value", offset)
		end
		OrderedMap.set(object, key, value)

		offset = skipWhitespace(text, offset)
		local byte = string.byte(text, offset)
		if byte == 125 then
			return object, offset + 1
		elseif byte ~= 44 then
			expected("}", offset)
		end
		offset += 1
	end
end

local function readArray(text: string, offset: number): ({ any }, number)
	local array: { any } = {}
	offset = skipWhitespace(text, offset + 1)
	if string.byte(text, offset) == 93 then
		return array, offset + 1
	end
	while true do
		local value
		value, offset = readValue(text, skipWhitespace(text, offset))
		table.insert(array, value)

		offset = skipWhitespace(text, offset)
		local byte = string.byte(text, offset)
		if byte == 93 then
			return array, offset + 1
		elseif byte ~= 44 then
			expected("]", offset)
		end
		offset += 1
	end
end

local function readNumber(text: string, offset: number): (any, number)
	local digits = string.match(text, "^[%d%.%-%+eE]+", offset)
	local value = if digits then tonumber(digits) else nil
	if digits ~= nil and value ~= nil then
		if string.find(digits, "[%.eE]") then
			return { float = Numbers.toFloat(value) }, offset + #digits
		elseif value >= Numbers.MIN_INT and value <= Numbers.MAX_INT then
			return value + 0, offset + #digits
		end
	end
	error(`Failed to parse number value: {digits or ""}`, 0)
end

function readValue(text: string, offset: number): (any, number)
	local byte = string.byte(text, offset)
	if byte == 34 then
		return readString(text, offset)
	elseif byte == 91 then
		return readArray(text, offset)
	elseif byte == 123 then
		return readObject(text, offset)
	elseif byte == 116 and string.sub(text, offset, offset + 3) == "true" then
		return true, offset + 4
	elseif byte == 102 and string.sub(text, offset, offset + 4) == "false" then
		return false, offset + 5
	elseif byte == 110 and string.sub(text, offset, offset + 3) == "null" then
		return NULL, offset + 4
	elseif byte ~= nil and (byte >= 48 and byte <= 57 or byte == 45 or byte == 43) then
		return readNumber(text, offset)
	end
	error(`Unhandled object type in JSON: {string.sub(text, offset, offset + 29)}`, 0)
end

function SimpleJson.parseObject(text: string): JsonObject
	-- inklecate starts its files with a byte order mark.
	local start = if string.sub(text, 1, 3) == "\239\187\191" then 4 else 1
	local value = readValue(text, skipWhitespace(text, start))
	if not SimpleJson.isObject(value) then
		error("Expected a JSON object", 0)
	end
	return value
end

-- Returns a value that was read, after checking its type. Saved states can come
-- from anywhere, and a wrong type would otherwise only cause errors later.
function SimpleJson.expect(value: any, expectedType: string, name: string): any
	local isValid: boolean
	if expectedType == "object" then
		isValid = SimpleJson.isObject(value)
	elseif expectedType == "array" then
		isValid = SimpleJson.isArray(value)
	else
		isValid = type(value) == expectedType
	end
	if not isValid then
		error(`expected {name} to be of type {expectedType}`, 0)
	end
	return value
end

-- Writer -------------------------------------------------------------------

export type Writer = {
	parts: { string },
	needsComma: boolean,
}

function SimpleJson.newWriter(): Writer
	return { parts = {}, needsComma = false }
end

function SimpleJson.finish(writer: Writer): string
	return table.concat(writer.parts)
end

-- Writes text that is already valid JSON as one value.
local function writeRaw(writer: Writer, text: string)
	if writer.needsComma then
		table.insert(writer.parts, ",")
	end
	table.insert(writer.parts, text)
	writer.needsComma = true
end

local function open(writer: Writer, bracket: string)
	writeRaw(writer, bracket)
	writer.needsComma = false
end

local function close(writer: Writer, bracket: string)
	table.insert(writer.parts, bracket)
	writer.needsComma = true
end

function SimpleJson.objectStart(writer: Writer)
	open(writer, "{")
end

function SimpleJson.objectEnd(writer: Writer)
	close(writer, "}")
end

function SimpleJson.arrayStart(writer: Writer)
	open(writer, "[")
end

function SimpleJson.arrayEnd(writer: Writer)
	close(writer, "]")
end

function SimpleJson.writeInt(writer: Writer, value: number)
	writeRaw(writer, Numbers.formatInt(value))
end

function SimpleJson.writeFloat(writer: Writer, value: number)
	local text: string = Numbers.formatFloat(value)
	if text == "Infinity" then
		text = "3.4E+38"
	elseif text == "-Infinity" then
		text = "-3.4E+38"
	elseif text == "NaN" then
		text = "0.0"
	end
	-- Without a fraction it would be read back as an integer.
	local isWhole = not string.find(text, "[%.E]")
	writeRaw(writer, if isWhole then text .. ".0" else text)
end

function SimpleJson.writeBool(writer: Writer, value: boolean)
	writeRaw(writer, if value then "true" else "false")
end

function SimpleJson.writeNull(writer: Writer)
	writeRaw(writer, "null")
end

local function escapeCharacter(character: string): string
	if character == "\n" then
		return "\\n"
	elseif character == "\t" then
		return "\\t"
	elseif character == "\\" or character == '"' then
		return "\\" .. character
	end
	return ""
end

local function quote(value: string): string
	return '"' .. string.gsub(value, '[%z\1-\31\\"]', escapeCharacter) .. '"'
end

function SimpleJson.writeString(writer: Writer, value: string)
	writeRaw(writer, quote(value))
end

-- Names are escaped because a flow can have any name that the game gives it.
function SimpleJson.property(writer: Writer, name: string)
	writeRaw(writer, quote(name) .. ":")
	writer.needsComma = false
end

return SimpleJson
