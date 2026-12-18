--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The store owns the player lock. Each story keeps its original ink JSON.
local GroupSave = {}

type Versions = { [string]: number }

local function array(value: any): boolean
	if type(value) ~= "table" then
		return false
	end
	local count = 0
	for index in value do
		if type(index) ~= "number" or index % 1 ~= 0 or index < 1 or index > #value then
			return false
		end
		count += 1
	end
	return count == #value
end

local function validSession(saved: any): boolean
	if type(saved) ~= "table" or type(saved.state) ~= "string" or not array(saved.lines) then
		return false
	end
	for _, line in saved.lines do
		if type(line) ~= "table" or type(line.text) ~= "string" or not array(line.tags) then
			return false
		end
		for _, tag in line.tags do
			if type(tag) ~= "string" then
				return false
			end
		end
	end
	return true
end

-- Migration is opt-in because an unlabelled save can fit several stories.
function GroupSave.read(data: any, versions: Versions, legacy: string?): { [string]: any }
	if data == nil then
		return {}
	end
	assert(type(data) == "table", "Invalid story group save")
	if data.groupVersion == nil and data.stories == nil then
		assert(legacy and versions[legacy], "Set legacyStory to import a single story save")
		assert(validSession(data), "Invalid single story save")
		return { [legacy] = data }
	end
	assert(data.groupVersion == 1 and data.state == nil, "Unsupported story group save")
	local slots = data.stories
	assert(type(slots) == "table" and next(slots) ~= nil, "Missing saved stories")
	local result = {}
	for id, slot in slots do
		assert(type(id) == "string" and versions[id], `Unknown saved story {id}`)
		assert(type(slot) == "table" and slot.id == id, `Mismatched saved story {id}`)
		assert(slot.version == versions[id], `Incompatible save version for {id}`)
		assert(validSession(slot.data), `Invalid save for {id}`)
		result[id] = slot.data
	end
	return result
end

function GroupSave.write(states: { [string]: any }, versions: Versions): any
	local slots = {}
	for id, version in versions do
		slots[id] = { id = id, version = version, data = assert(states[id], "Missing story state") }
	end
	return { groupVersion = 1, stories = slots }
end

return GroupSave
