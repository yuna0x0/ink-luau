--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- A LIST as declared in ink: the names of its items and their values.

local OrderedMap = require("./OrderedMap")

-- One item of a list. `originName` is the LIST it was declared in.
export type InkListItem = {
	read originName: string,
	read itemName: string,
	-- The name with its LIST: "LIST.item"
	read fullName: string,
	read value: number,
}

-- A LIST with its items by name
export type ListDefinition = {
	name: string,
	items: OrderedMap.OrderedMap<string, InkListItem>,
}

local ListDefinition = {}

function ListDefinition.newItem(originName: string, itemName: string, value: number): InkListItem
	return table.freeze({
		originName = originName,
		itemName = itemName,
		fullName = `{originName}.{itemName}`,
		value = value,
	})
end

function ListDefinition.new(
	name: string,
	values: OrderedMap.OrderedMap<string, number>
): ListDefinition
	local items: OrderedMap.OrderedMap<string, InkListItem> = OrderedMap.new() :: any
	for _, itemName in values.keys do
		OrderedMap.set(
			items,
			itemName,
			ListDefinition.newItem(name, itemName, values.values[itemName])
		)
	end
	return { name = name, items = items }
end

function ListDefinition.itemWithValue(definition: ListDefinition, value: number): InkListItem?
	for _, itemName in definition.items.keys do
		local item = definition.items.values[itemName]
		if item.value == value then
			return item
		end
	end
	return nil
end

return ListDefinition
