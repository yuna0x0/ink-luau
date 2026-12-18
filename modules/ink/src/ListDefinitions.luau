--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- All LISTs declared in a story.

local ListDefinition = require("./ListDefinition")
local Objects = require("./Objects")
local OrderedMap = require("./OrderedMap")
local SimpleJson = require("./SimpleJson")

type ListDefinition = ListDefinition.ListDefinition

export type ListDefinitions = {
	names: { string },
	definitions: { [string]: ListDefinition },
	-- A list with the given item, found by "item" or "list.item".
	findSingleItemList: (self: ListDefinitions, name: string) -> Objects.ListValue?,
	_singleItemLists: { [string]: Objects.ListValue },
}

local ListDefinitions = {}

local function findSingleItemList(self: ListDefinitions, name: string): Objects.ListValue?
	return self._singleItemLists[name]
end

function ListDefinitions.new(definitions: { ListDefinition }): ListDefinitions
	local result: ListDefinitions = {
		names = {},
		definitions = {},
		findSingleItemList = findSingleItemList,
		_singleItemLists = {},
	}
	for _, definition in definitions do
		table.insert(result.names, definition.name)
		result.definitions[definition.name] = definition
		for _, itemName in definition.items.keys do
			local item = definition.items.values[itemName]
			local list = Objects.newListFromItem(item)
			-- The compiler reports item names that are ambiguous, so it does not
			-- matter here that a later LIST replaces an earlier one.
			result._singleItemLists[item.itemName] = list
			result._singleItemLists[item.fullName] = list
		end
	end
	return result
end

function ListDefinitions.read(json: SimpleJson.JsonObject): ListDefinitions
	local definitions: { ListDefinition } = {}
	for _, name in json.keys do
		table.insert(definitions, ListDefinition.new(name, json.values[name]))
	end
	return ListDefinitions.new(definitions)
end

function ListDefinitions.write(writer: SimpleJson.Writer, lists: ListDefinitions)
	SimpleJson.objectStart(writer)
	for _, name in lists.names do
		SimpleJson.property(writer, name)
		SimpleJson.objectStart(writer)
		local items: OrderedMap.OrderedMap<string, ListDefinition.InkListItem> =
			lists.definitions[name].items
		for _, itemName in items.keys do
			SimpleJson.property(writer, itemName)
			SimpleJson.writeInt(writer, items.values[itemName].value)
		end
		SimpleJson.objectEnd(writer)
	end
	SimpleJson.objectEnd(writer)
end

return ListDefinitions
