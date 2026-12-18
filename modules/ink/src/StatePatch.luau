--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Changes that are kept apart from the main state, so that they can be dropped
-- when the story turns out to have run too far ahead.

local Objects = require("./Objects")
local OrderedMap = require("./OrderedMap")

type OrderedMap<K, V> = OrderedMap.OrderedMap<K, V>

export type StatePatch = {
	globals: OrderedMap<string, Objects.Object>,
	changedVariables: OrderedMap<string, boolean>,
	visitCounts: OrderedMap<Objects.Container, number>,
	turnIndices: OrderedMap<Objects.Container, number>,
}

local StatePatch = {}

function StatePatch.new(toCopy: StatePatch?): StatePatch
	if toCopy then
		return {
			globals = OrderedMap.copy(toCopy.globals),
			changedVariables = OrderedMap.copy(toCopy.changedVariables),
			visitCounts = OrderedMap.copy(toCopy.visitCounts),
			turnIndices = OrderedMap.copy(toCopy.turnIndices),
		}
	end
	return {
		globals = OrderedMap.new() :: any,
		changedVariables = OrderedMap.new() :: any,
		visitCounts = OrderedMap.new() :: any,
		turnIndices = OrderedMap.new() :: any,
	}
end

return StatePatch
