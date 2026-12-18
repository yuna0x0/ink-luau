--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The generator behind .NET's `new System.Random(seed)`. ink creates one from
-- a seed for every shuffle and every RANDOM call, so matching its results
-- needs the same algorithm.

local Numbers = require("./Numbers")

local toInt = Numbers.toInt
local MAX_INT = Numbers.MAX_INT

export type SeededRandom = {
	next: (self: SeededRandom) -> number,
	_state: { number },
	_index: number,
	_offsetIndex: number,
}

local SeededRandom = {}
SeededRandom.__index = SeededRandom

function SeededRandom.new(seed: number): SeededRandom
	local state = table.create(55, 0)

	local subtraction = if seed == Numbers.MIN_INT then MAX_INT else math.abs(seed)
	local previous = 161803398 - subtraction
	state[55] = previous

	local current = 1
	local position = 0
	for _ = 1, 54 do
		position += 21
		if position >= 55 then
			position -= 55
		end
		state[position] = current
		current = previous - current
		if current < 0 then
			current += MAX_INT
		end
		previous = state[position]
	end

	for _ = 1, 4 do
		for i = 1, 55 do
			local other = i + 30
			if other >= 55 then
				other -= 55
			end
			local value = toInt(state[i] - state[1 + other])
			if value < 0 then
				value += MAX_INT
			end
			state[i] = value
		end
	end

	return setmetatable({ _state = state, _index = 0, _offsetIndex = 21 }, SeededRandom) :: any
end

-- A whole number from 0 to 2^31 - 2.
function SeededRandom.next(self: SeededRandom): number
	local index = self._index + 1
	if index >= 56 then
		index = 1
	end
	local offsetIndex = self._offsetIndex + 1
	if offsetIndex >= 56 then
		offsetIndex = 1
	end

	local result = self._state[index] - self._state[offsetIndex]
	if result == MAX_INT then
		result -= 1
	end
	if result < 0 then
		result += MAX_INT
	end

	self._state[index] = result
	self._index = index
	self._offsetIndex = offsetIndex
	return result
end

return SeededRandom
