--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- A map that remembers the order in which its keys were added, like the .NET
-- dictionaries that ink iterates over. Read a value with `map.values[key]`, and
-- iterate with `for _, key in map.keys do`.

export type OrderedMap<K, V> = {
	keys: { K },
	values: { [K]: V },
}

local OrderedMap = {}

function OrderedMap.new<K, V>(): OrderedMap<K, V>
	return { keys = {}, values = {} }
end

function OrderedMap.set<K, V>(map: OrderedMap<K, V>, key: K, value: V)
	if map.values[key] == nil then
		table.insert(map.keys, key)
	end
	map.values[key] = value
end

function OrderedMap.remove<K, V>(map: OrderedMap<K, V>, key: K)
	if map.values[key] ~= nil then
		map.values[key] = nil
		table.remove(map.keys, table.find(map.keys, key) :: number)
	end
end

function OrderedMap.copy<K, V>(map: OrderedMap<K, V>): OrderedMap<K, V>
	return { keys = table.clone(map.keys), values = table.clone(map.values) }
end

return OrderedMap
