--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The value of a list variable: a set of items, each of which comes from a LIST
-- declared in ink.

local ListDefinition = require("./ListDefinition")
local Numbers = require("./Numbers")
local OrderedMap = require("./OrderedMap")
local Text = require("./Text")
local class = require("./class")

type ListDefinition = ListDefinition.ListDefinition
export type InkListItem = ListDefinition.InkListItem

-- The part of a story that is needed to look up list items by name.
type StoryWithLists = {
	listDefinitions: {
		definitions: { [string]: ListDefinition },
		findSingleItemList: (self: any, name: string) -> { read value: any }?,
	},
}

export type InkList = {
	-- Computed properties
	read Count: number,
	read maxItem: InkListItem?,
	read minItem: InkListItem?,
	read singleItem: InkListItem?,
	read orderedItems: { InkListItem },
	read inverse: InkList,
	read all: InkList,
	read originNames: { string }?,
	read originOfMaxItem: ListDefinition?,

	AddItem: (self: InkList, item: InkListItem | string, story: any?) -> (),
	RemoveItem: (self: InkList, item: InkListItem) -> (),
	ContainsItem: (self: InkList, item: InkListItem) -> boolean,
	ContainsItemNamed: (self: InkList, itemName: string) -> boolean,
	Contains: (self: InkList, other: InkList | string) -> boolean,
	HasIntersection: (self: InkList, other: InkList) -> boolean,
	Union: (self: InkList, other: InkList) -> InkList,
	Intersect: (self: InkList, other: InkList) -> InkList,
	Without: (self: InkList, other: InkList) -> InkList,
	GreaterThan: (self: InkList, other: InkList) -> boolean,
	GreaterThanOrEquals: (self: InkList, other: InkList) -> boolean,
	LessThan: (self: InkList, other: InkList) -> boolean,
	LessThanOrEquals: (self: InkList, other: InkList) -> boolean,
	MaxAsList: (self: InkList) -> InkList,
	MinAsList: (self: InkList) -> InkList,
	ListWithSubRange: (self: InkList, min: number | InkList, max: number | InkList) -> InkList,
	Equals: (self: InkList, other: any) -> boolean,
	SetInitialOriginNames: (self: InkList, names: { string }?) -> (),

	-- The LISTs that the items are from
	origins: { ListDefinition }?,
	_items: OrderedMap.OrderedMap<string, InkListItem>,
	_originNames: { string }?,
}

local methods = {}
local getters = {}
local metatable = class("InkList", methods, getters)

metatable.__tostring = function(self: InkList): string
	local names = {}
	for _, item in self.orderedItems do
		table.insert(names, item.itemName)
	end
	return table.concat(names, ", ")
end
metatable.__len = function(self: InkList): number
	return #self._items.keys
end
-- `for _, item in list do` visits the items in the order they were added.
metatable.__iter = function(self: InkList)
	local items = {}
	for _, key in self._items.keys do
		table.insert(items, self._items.values[key])
	end
	return next, items
end

local InkList = {}

-- Whether a value is an ink list.
function InkList.is(value: any): boolean
	return type(value) == "table" and getmetatable(value) == metatable
end

local function empty(): InkList
	return setmetatable({ _items = OrderedMap.new() }, metatable) :: any
end

function InkList.copy(list: InkList): InkList
	local names = list.originNames
	local origins = rawget(list :: any, "origins")
	return setmetatable({
		_items = OrderedMap.copy(list._items),
		_originNames = if names then table.clone(names) else nil,
		origins = if origins then table.clone(origins) else nil,
	}, metatable) :: any
end

-- An empty list. With the name of a LIST and the story it is declared in, items
-- of that LIST can be added to it by name.
function InkList.new(originName: string?, story: any?): InkList
	local list = empty()
	if originName ~= nil then
		local definition = if story
			then (story :: StoryWithLists).listDefinitions.definitions[originName]
			else nil
		if definition == nil then
			error(
				`InkList origin could not be found in story when constructing new list: {originName}`,
				2
			)
		end
		list._originNames = { originName }
		list.origins = { definition }
	end
	return list
end

-- A list with one item, looked up in the story by "item" or "list.item".
function InkList.FromString(itemName: string, story: any): InkList
	if itemName == "" then
		return empty()
	end
	local found = (story :: StoryWithLists).listDefinitions:findSingleItemList(itemName)
	if found == nil then
		error(
			`Could not find the InkListItem from the string '{itemName}' to create an InkList because it doesn't exist in the original list definition in ink.`,
			2
		)
	end
	return InkList.copy(found.value)
end

-- Adds without looking up the item.
function InkList.insert(list: InkList, item: InkListItem)
	OrderedMap.set(list._items, item.fullName, item)
end

function InkList.fromItem(item: InkListItem?): InkList
	local list = empty()
	if item then
		InkList.insert(list, item)
	end
	return list
end

-- The number of items
function getters.Count(self: InkList): number
	return #self._items.keys
end

-- The item of a list that has only one. Otherwise the one added first
function getters.singleItem(self: InkList): InkListItem?
	local key = self._items.keys[1]
	return if key then self._items.values[key] else nil
end

-- The item with the highest value
function getters.maxItem(self: InkList): InkListItem?
	local max: InkListItem? = getters.singleItem(self)
	for _, key in self._items.keys do
		local item = self._items.values[key]
		if max and item.value > max.value then
			max = item
		end
	end
	return max
end

-- The item with the lowest value
function getters.minItem(self: InkList): InkListItem?
	local min: InkListItem? = getters.singleItem(self)
	for _, key in self._items.keys do
		local item = self._items.values[key]
		if min and item.value < min.value then
			min = item
		end
	end
	return min
end

-- Sorted by value, then by the name of the LIST.
function getters.orderedItems(self: InkList): { InkListItem }
	local ordered: { InkListItem } = {}
	local position: { [InkListItem]: number } = {}
	for i, key in self._items.keys do
		local item = self._items.values[key]
		ordered[i] = item
		position[item] = i
	end
	table.sort(ordered, function(left: InkListItem, right: InkListItem): boolean
		if left.value ~= right.value then
			return left.value < right.value
		end
		local comparison = Text.compareNames(left.originName, right.originName)
		if comparison ~= 0 then
			return comparison < 0
		end
		return position[left] < position[right]
	end)
	return ordered
end

-- The items of its LISTs that are not in this list, like LIST_INVERT
function getters.inverse(self: InkList): InkList
	local list = empty()
	for _, origin in self.origins or {} do
		for _, itemName in origin.items.keys do
			local item = origin.items.values[itemName]
			if self._items.values[item.fullName] == nil then
				InkList.insert(list, item)
			end
		end
	end
	return list
end

-- All items of its LISTs, like LIST_ALL
function getters.all(self: InkList): InkList
	local list = empty()
	for _, origin in self.origins or {} do
		for _, itemName in origin.items.keys do
			InkList.insert(list, origin.items.values[itemName])
		end
	end
	return list
end

-- The LIST of every item. An empty list keeps the names it had before it
-- became empty, so that LIST_ALL still works on it.
function getters.originNames(self: InkList): { string }?
	if #self._items.keys > 0 then
		local names = {}
		for _, key in self._items.keys do
			table.insert(names, self._items.values[key].originName)
		end
		self._originNames = names
	end
	return self._originNames
end

-- The LIST of the item with the highest value
function getters.originOfMaxItem(self: InkList): ListDefinition?
	local max = self.maxItem
	for _, origin in self.origins or {} do
		if max and origin.name == max.originName then
			return origin
		end
	end
	return nil
end

-- Sets the LISTs of an empty list by name.
function methods.SetInitialOriginNames(self: InkList, names: { string }?)
	self._originNames = if names then table.clone(names) else nil
end

-- Adds an item given as an item of another list, or by name. The LIST it
-- belongs to has to be known to this list: it holds an item of that LIST, or
-- was created for it. A name that is not known is looked up in `story`, if given.
function methods.AddItem(self: InkList, item: InkListItem | string, story: any?)
	if type(item) ~= "string" then
		for _, origin in self.origins or {} do
			if origin.name == item.originName then
				local known = origin.items.values[item.itemName]
				if known == nil then
					error(
						`Could not add the item {item.fullName} to this list because it doesn't exist in the original list definition in ink.`,
						2
					)
				end
				InkList.insert(self, known)
				return
			end
		end
		error(
			"Failed to add item to list because the item was from a new list definition that wasn't previously known to this list. Only items from previously known lists can be used, so that the int value can be found.",
			2
		)
	end

	local found: ListDefinition? = nil
	for _, origin in self.origins or {} do
		if origin.items.values[item] ~= nil then
			if found ~= nil then
				error(
					`Could not add the item {item} to this list because it could come from either {origin.name} or {found.name}`,
					2
				)
			end
			found = origin
		end
	end
	if found ~= nil then
		InkList.insert(self, found.items.values[item])
	elseif story ~= nil then
		InkList.insert(self, InkList.FromString(item, story).singleItem :: InkListItem)
	else
		error(
			`Could not add the item {item} to this list because it isn't known to any list definitions previously associated with this list, and no ink Story object was provided to create it from.`,
			2
		)
	end
end

-- Removes an item, if the list has it.
function methods.RemoveItem(self: InkList, item: InkListItem)
	OrderedMap.remove(self._items, item.fullName)
end

-- Whether this list has an item.
function methods.ContainsItem(self: InkList, item: InkListItem): boolean
	return self._items.values[item.fullName] ~= nil
end

-- Whether this list has an item of this name, without the name of its LIST.
function methods.ContainsItemNamed(self: InkList, itemName: string): boolean
	for _, key in self._items.keys do
		if self._items.values[key].itemName == itemName then
			return true
		end
	end
	return false
end

-- Whether this list holds every item of another list, or an item of that name.
function methods.Contains(self: InkList, other: InkList | string): boolean
	if type(other) == "string" then
		return methods.ContainsItemNamed(self, other)
	end
	if #other._items.keys == 0 or #self._items.keys == 0 then
		return false
	end
	for _, key in other._items.keys do
		if self._items.values[key] == nil then
			return false
		end
	end
	return true
end

-- Whether the lists have an item in common.
function methods.HasIntersection(self: InkList, other: InkList): boolean
	for _, key in self._items.keys do
		if other._items.values[key] ~= nil then
			return true
		end
	end
	return false
end

-- A new list with the items of both.
function methods.Union(self: InkList, other: InkList): InkList
	local union = InkList.copy(self)
	for _, key in other._items.keys do
		OrderedMap.set(union._items, key, other._items.values[key])
	end
	return union
end

-- A new list with the items that are in both.
function methods.Intersect(self: InkList, other: InkList): InkList
	local intersection = empty()
	for _, key in self._items.keys do
		if other._items.values[key] ~= nil then
			OrderedMap.set(intersection._items, key, self._items.values[key])
		end
	end
	return intersection
end

-- A new list without the items of the other one.
function methods.Without(self: InkList, other: InkList): InkList
	local result = InkList.copy(self)
	for _, key in other._items.keys do
		OrderedMap.remove(result._items, key)
	end
	return result
end

local function bounds(list: InkList): (number, number)
	return (list.minItem :: InkListItem).value, (list.maxItem :: InkListItem).value
end

-- Whether every item has a higher value than all items of the other list.
function methods.GreaterThan(self: InkList, other: InkList): boolean
	if #self._items.keys == 0 then
		return false
	elseif #other._items.keys == 0 then
		return true
	end
	local min = bounds(self)
	local _, otherMax = bounds(other)
	return min > otherMax
end

-- Whether the lowest and the highest value are at least those of the other list.
function methods.GreaterThanOrEquals(self: InkList, other: InkList): boolean
	if #self._items.keys == 0 then
		return false
	elseif #other._items.keys == 0 then
		return true
	end
	local min, max = bounds(self)
	local otherMin, otherMax = bounds(other)
	return min >= otherMin and max >= otherMax
end

-- Whether every item has a lower value than all items of the other list.
function methods.LessThan(self: InkList, other: InkList): boolean
	if #other._items.keys == 0 then
		return false
	elseif #self._items.keys == 0 then
		return true
	end
	local _, max = bounds(self)
	local otherMin = bounds(other)
	return max < otherMin
end

-- Whether the lowest and the highest value are at most those of the other list.
function methods.LessThanOrEquals(self: InkList, other: InkList): boolean
	if #other._items.keys == 0 then
		return false
	elseif #self._items.keys == 0 then
		return true
	end
	local min, max = bounds(self)
	local otherMin, otherMax = bounds(other)
	return max <= otherMax and min <= otherMin
end

-- A new list with the item of the highest value.
function methods.MaxAsList(self: InkList): InkList
	return InkList.fromItem(self.maxItem)
end

-- A new list with the item of the lowest value.
function methods.MinAsList(self: InkList): InkList
	return InkList.fromItem(self.minItem)
end

-- The items between two bounds, each of which is a value or a list. Of a list,
-- the smallest item is used as the lower bound, and the largest as the upper.
function methods.ListWithSubRange(
	self: InkList,
	min: number | InkList,
	max: number | InkList
): InkList
	local subList = empty()
	if #self._items.keys == 0 then
		return subList
	end

	local minValue, maxValue = 0, Numbers.MAX_INT
	if type(min) == "number" then
		minValue = min
	elseif InkList.is(min) and #min._items.keys > 0 then
		minValue = (min.minItem :: InkListItem).value
	end
	if type(max) == "number" then
		maxValue = max
	elseif InkList.is(max) and #max._items.keys > 0 then
		maxValue = (max.maxItem :: InkListItem).value
	end

	methods.SetInitialOriginNames(subList, self.originNames)
	for _, key in self._items.keys do
		local item = self._items.values[key]
		if item.value >= minValue and item.value <= maxValue then
			InkList.insert(subList, item)
		end
	end
	return subList
end

-- Whether another list holds the same items.
function methods.Equals(self: InkList, other: any): boolean
	if not InkList.is(other) or #other._items.keys ~= #self._items.keys then
		return false
	end
	for _, key in self._items.keys do
		if other._items.values[key] == nil then
			return false
		end
	end
	return true
end

return InkList
