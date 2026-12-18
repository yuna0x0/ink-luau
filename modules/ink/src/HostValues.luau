--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Converts between ink values and the Luau values that a game works with.
--
-- A Luau number does not say whether it is an integer or a float, which ink
-- needs to know: 3 / 2 is 1 with integers and 1.5 with floats. A whole number
-- that fits becomes an integer and any other number a float, unless it is
-- wrapped by `float` or `int`.

local InkList = require("./InkList")
local Numbers = require("./Numbers")
local Objects = require("./Objects")
local Path = require("./Path")

type Value = Objects.Value

-- A number with an explicit ink type, made by `float` or `int`.
export type TypedNumber = { read inkType: "Int" | "Float", read value: number }

local HostValues = {}

-- Makes a number an ink float, also a whole one.
function HostValues.float(value: number): TypedNumber
	return table.freeze({ inkType = "Float" :: "Float", value = Numbers.toFloat(value) })
end

-- Makes a number an ink integer. The part after the point is dropped.
function HostValues.int(value: number): TypedNumber
	return table.freeze({ inkType = "Int" :: "Int", value = Numbers.floatToInt(value) })
end

function HostValues.toHost(value: Value): any
	return value.value
end

-- Returns nil when there is no ink type for the value. With `preferFloat`, a
-- whole number becomes a float as well.
function HostValues.fromHost(value: any, preferFloat: boolean?): Value?
	if type(value) == "boolean" then
		return Objects.newBool(value)
	elseif type(value) == "number" then
		local fitsInt = value % 1 == 0 and value >= Numbers.MIN_INT and value <= Numbers.MAX_INT
		if fitsInt and not preferFloat then
			return Objects.newInt(value + 0)
		end
		return Objects.newFloat(Numbers.toFloat(value))
	elseif type(value) == "string" then
		return Objects.newString(value)
	elseif InkList.is(value) then
		return Objects.newList(value)
	elseif Path.isPath(value) then
		return Objects.newDivertTarget(value)
	elseif type(value) == "table" and value.inkType == "Float" then
		return Objects.newFloat(value.value)
	elseif type(value) == "table" and value.inkType == "Int" then
		return Objects.newInt(value.value)
	end
	return nil
end

return HostValues
