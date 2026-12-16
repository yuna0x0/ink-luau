--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The operators and built-in functions that work on values alone, by the name
-- they have in compiled stories.

local InkList = require("./InkList")
local Numbers = require("./Numbers")
local Objects = require("./Objects")
local Path = require("./Path")
local StoryException = require("./StoryException")

type Object = Objects.Object
type Value = Objects.Value
type InkListItem = InkList.InkListItem

-- What an operation does for each type of operand. Booleans are converted to
-- integers first, so there is no entry for them.
type Operation = {
	parameters: number,
	Int: ((any, any) -> Value)?,
	Float: ((any, any) -> Value)?,
	String: ((any, any) -> Value)?,
	List: ((any, any) -> Value)?,
	DivertTarget: ((any, any) -> Value)?,
}

local newBool, newInt, newString, newList =
	Objects.newBool, Objects.newInt, Objects.newString, Objects.newList
local toInt, toFloat = Numbers.toInt, Numbers.toFloat

local function newFloat(value: number): Value
	return Objects.newFloat(toFloat(value))
end

local function identityInt(x: number): Value
	return newInt(x)
end

local OPERATIONS: { [string]: Operation } = {
	["+"] = {
		parameters = 2,
		Int = function(x, y)
			return newInt(toInt(x + y))
		end,
		Float = function(x, y)
			return newFloat(x + y)
		end,
		String = function(x, y)
			return newString(x .. y)
		end,
		List = function(x, y)
			return newList(x:Union(y))
		end,
	},
	["-"] = {
		parameters = 2,
		Int = function(x, y)
			return newInt(toInt(x - y))
		end,
		Float = function(x, y)
			return newFloat(x - y)
		end,
		List = function(x, y)
			return newList(x:Without(y))
		end,
	},
	["*"] = {
		parameters = 2,
		Int = function(x, y)
			return newInt(Numbers.multiplyInts(x, y))
		end,
		Float = function(x, y)
			return newFloat(x * y)
		end,
	},
	["/"] = {
		parameters = 2,
		Int = function(x, y)
			return newInt(Numbers.divideInts(x, y))
		end,
		Float = function(x, y)
			return newFloat(x / y)
		end,
	},
	["%"] = {
		parameters = 2,
		Int = function(x, y)
			return newInt(Numbers.remainderInts(x, y))
		end,
		Float = function(x, y)
			return newFloat(Numbers.remainderFloats(x, y))
		end,
	},
	-- Negation, as opposed to subtraction
	["_"] = {
		parameters = 1,
		Int = function(x)
			return newInt(toInt(-x))
		end,
		Float = function(x)
			return newFloat(-x)
		end,
	},
	["=="] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x == y)
		end,
		Float = function(x, y)
			return newBool(x == y)
		end,
		String = function(x, y)
			return newBool(x == y)
		end,
		List = function(x, y)
			return newBool(x:Equals(y))
		end,
		DivertTarget = function(x, y)
			return newBool(Path.equals(x, y))
		end,
	},
	["!="] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x ~= y)
		end,
		Float = function(x, y)
			return newBool(x ~= y)
		end,
		String = function(x, y)
			return newBool(x ~= y)
		end,
		List = function(x, y)
			return newBool(not x:Equals(y))
		end,
		DivertTarget = function(x, y)
			return newBool(not Path.equals(x, y))
		end,
	},
	[">"] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x > y)
		end,
		Float = function(x, y)
			return newBool(x > y)
		end,
		List = function(x, y)
			return newBool(x:GreaterThan(y))
		end,
	},
	["<"] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x < y)
		end,
		Float = function(x, y)
			return newBool(x < y)
		end,
		List = function(x, y)
			return newBool(x:LessThan(y))
		end,
	},
	[">="] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x >= y)
		end,
		Float = function(x, y)
			return newBool(x >= y)
		end,
		List = function(x, y)
			return newBool(x:GreaterThanOrEquals(y))
		end,
	},
	["<="] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x <= y)
		end,
		Float = function(x, y)
			return newBool(x <= y)
		end,
		List = function(x, y)
			return newBool(x:LessThanOrEquals(y))
		end,
	},
	["!"] = {
		parameters = 1,
		Int = function(x)
			return newBool(x == 0)
		end,
		Float = function(x)
			return newBool(x == 0)
		end,
		List = function(x)
			return newInt(if x.Count == 0 then 1 else 0)
		end,
	},
	["&&"] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x ~= 0 and y ~= 0)
		end,
		Float = function(x, y)
			return newBool(x ~= 0 and y ~= 0)
		end,
		List = function(x, y)
			return newBool(x.Count > 0 and y.Count > 0)
		end,
	},
	["||"] = {
		parameters = 2,
		Int = function(x, y)
			return newBool(x ~= 0 or y ~= 0)
		end,
		Float = function(x, y)
			return newBool(x ~= 0 or y ~= 0)
		end,
		List = function(x, y)
			return newBool(x.Count > 0 or y.Count > 0)
		end,
	},
	["MIN"] = {
		parameters = 2,
		Int = function(x, y)
			return newInt(math.min(x, y))
		end,
		Float = function(x, y)
			return newFloat(Numbers.minFloats(x, y))
		end,
	},
	["MAX"] = {
		parameters = 2,
		Int = function(x, y)
			return newInt(math.max(x, y))
		end,
		Float = function(x, y)
			return newFloat(Numbers.maxFloats(x, y))
		end,
	},
	["POW"] = {
		parameters = 2,
		-- A float, because of cases such as POW(2, -1)
		Int = function(x, y)
			return newFloat(Numbers.power(x, y))
		end,
		Float = function(x, y)
			return newFloat(Numbers.power(x, y))
		end,
	},
	["FLOOR"] = {
		parameters = 1,
		Int = identityInt,
		Float = function(x)
			return newFloat(math.floor(x))
		end,
	},
	["CEILING"] = {
		parameters = 1,
		Int = identityInt,
		Float = function(x)
			return newFloat(math.ceil(x))
		end,
	},
	["INT"] = {
		parameters = 1,
		Int = identityInt,
		Float = function(x)
			return newInt(Numbers.floatToInt(x))
		end,
	},
	["FLOAT"] = {
		parameters = 1,
		Int = function(x)
			return newFloat(x)
		end,
		Float = function(x)
			return newFloat(x)
		end,
	},
	["?"] = {
		parameters = 2,
		String = function(x, y)
			return newBool(string.find(x, y, 1, true) ~= nil)
		end,
		List = function(x, y)
			return newBool(x:Contains(y))
		end,
	},
	["!?"] = {
		parameters = 2,
		String = function(x, y)
			return newBool(string.find(x, y, 1, true) == nil)
		end,
		List = function(x, y)
			return newBool(not x:Contains(y))
		end,
	},
	["^"] = {
		parameters = 2,
		List = function(x, y)
			return newList(x:Intersect(y))
		end,
	},
	["LIST_MIN"] = {
		parameters = 1,
		List = function(x)
			return newList(x:MinAsList())
		end,
	},
	["LIST_MAX"] = {
		parameters = 1,
		List = function(x)
			return newList(x:MaxAsList())
		end,
	},
	["LIST_ALL"] = {
		parameters = 1,
		List = function(x)
			return newList(x.all)
		end,
	},
	["LIST_COUNT"] = {
		parameters = 1,
		List = function(x)
			return newInt(x.Count)
		end,
	},
	["LIST_VALUE"] = {
		parameters = 1,
		List = function(x)
			local max = x.maxItem
			return newInt(if max then max.value else 0)
		end,
	},
	["LIST_INVERT"] = {
		parameters = 1,
		List = function(x)
			return newList(x.inverse)
		end,
	},
}

local NativeFunctions = {}

function NativeFunctions.exists(name: string): boolean
	return OPERATIONS[name] ~= nil
end

function NativeFunctions.parameterCount(name: string): number
	return OPERATIONS[name].parameters
end

local function perform(name: string, values: { Value }): Value
	local kind = values[1].kind
	local operation = (OPERATIONS[name] :: any)[kind]
	if operation == nil then
		return StoryException.throw(`Cannot perform operation '{name}' on {kind}`)
	end
	local second = values[2]
	return (operation :: any)(values[1].value, if second then second.value else nil)
end

-- `list + 1` moves every item to the one with the next value in its LIST.
local function moveItems(name: string, list: Objects.ListValue, by: Objects.IntValue): Value
	local result = InkList.new()
	for _, item in (list.value :: any) :: { InkListItem } do
		local target = toInt(if name == "+" then item.value + by.value else item.value - by.value)
		for _, origin in list.value.origins or {} do
			if origin.name == item.originName then
				for _, itemName in origin.items.keys do
					local candidate = origin.items.values[itemName]
					if candidate.value == target then
						if result:ContainsItem(candidate) then
							error(
								`An item with the same key has already been added. Key: {candidate.fullName}`,
								0
							)
						end
						InkList.insert(result, candidate)
						break
					end
				end
				break
			end
		end
	end
	return newList(result)
end

local function performOnLists(name: string, left: Value, right: Value): Value
	if (name == "+" or name == "-") and left.kind == "List" and right.kind == "Int" then
		return moveItems(name, left, right)
	end
	if left.kind == "List" and right.kind == "List" then
		return perform(name, { left, right })
	end
	if name == "&&" then
		return newBool(Objects.isTruthy(left) and Objects.isTruthy(right))
	elseif name == "||" then
		return newBool(Objects.isTruthy(left) or Objects.isTruthy(right))
	end
	return StoryException.throw(
		`Can not call use '{name}' operation on {left.kind} and {right.kind}`
	)
end

function NativeFunctions.call(name: string, parameters: { Object }): Value
	local hasList = false
	for _, parameter in parameters do
		if parameter.kind == "Void" then
			return StoryException.throw(
				`Attempting to perform {name} on a void value. Did you forget to 'return' a value from a function you called here?`
			)
		elseif not Objects.isValue(parameter) then
			error(`Attempting to perform {name} on something that is not a value`, 0)
		elseif parameter.kind == "List" then
			hasList = true
		end
	end
	local values: { Value } = parameters :: any

	-- Operations on lists do not follow the usual conversion rules.
	if hasList then
		if #values == 2 then
			return performOnLists(name, values[1], values[2])
		end
		return perform(name, values)
	end

	local kind = "Int"
	for _, value in values do
		if Objects.VALUE_RANK[value.kind] > Objects.VALUE_RANK[kind] then
			kind = value.kind
		end
	end
	local converted: { Value } = {}
	for _, value in values do
		table.insert(converted, Objects.cast(value, kind))
	end
	return perform(name, converted)
end

return NativeFunctions
