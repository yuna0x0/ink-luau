--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Encoding = game:GetService("EncodingService")
local Http = game:GetService("HttpService")
local Project = require(script.Parent.core.Project)

-- Settings keys cannot contain dots and raw source can contain escaped quotes.
-- Encode the whole envelope, including filenames, before giving it to Studio.
export type Draft = {
	main: string,
	files: Project.Files,
	time: number,
	active: string,
	project: string?,
	renamedFrom: string?,
	modified: { string }?,
}
export type Snapshot = { key: string, value: string, draft: Draft }

local function encode(data: Draft): string
	return buffer.tostring(Encoding:Base64Encode(buffer.fromstring(Http:JSONEncode(data))))
end

local function decode(value: string): Draft
	local data = Http:JSONDecode(buffer.tostring(Encoding:Base64Decode(buffer.fromstring(value))))
	assert(
		type(data) == "table" and type(data.files) == "table" and type(data.main) == "string",
		"Invalid ink draft"
	)
	assert(
		data.files[data.main]
			and type(data.time) == "number"
			and type(data.active) == "string"
			and (data.project == nil or type(data.project) == "string")
			and (data.renamedFrom == nil or type(data.renamedFrom) == "string"),
		"Invalid ink draft"
	)
	if data.modified ~= nil then
		assert(type(data.modified) == "table", "Invalid ink draft")
		for _, name in data.modified do
			assert(type(name) == "string", "Invalid ink draft")
		end
	end
	for name, text in data.files do
		assert(
			type(name) == "string" and type(text) == "string" and utf8.len(text),
			"Invalid ink draft"
		)
	end
	if data.project and not string.find(data.project, "%S") then
		data.project = nil
	end
	return data
end

-- Use separate slots for simultaneous windows. Local places without a place ID
-- share a recovery list, so restoration always creates a detached project.
return function(settings: Plugin, scope: string)
	local prefix = "InkDraftV1_" .. scope .. "_"
	local owned: Snapshot? = nil

	-- A transient nil is possible when another Studio window writes settings.
	local occupied: { [string]: boolean } = {}
	local function read(key: string): any
		local value = settings:GetSetting(key)
		if value ~= nil then
			occupied[key] = value ~= ""
		end
		return value
	end
	local function list(): { Snapshot }
		local current = owned
		local drafts: { Snapshot } = {}
		for i = 1, 8 do
			local key = prefix .. i
			local value = read(key)
			if value and value ~= "" and (not current or current.key ~= key) then
				local ok, draft = pcall(decode, value)
				if ok then
					table.insert(drafts, { key = key, value = value, draft = draft })
				end
			end
		end
		table.sort(drafts, function(a: Snapshot, b: Snapshot)
			return a.draft.time > b.draft.time
		end)
		return drafts
	end

	local function write(
		files: Project.Files,
		main: string,
		active: string,
		project: string?,
		baseline: Project.Files?,
		renamedFrom: string?
	)
		local modified = {}
		if baseline then
			for name, text in files do
				if baseline[name] ~= text then
					table.insert(modified, name)
				end
			end
		end
		local draft: Draft = {
			files = files,
			main = main,
			active = active,
			time = os.time(),
			project = project,
			renamedFrom = renamedFrom,
			modified = modified,
		}
		local value = encode(draft)
		local key: string? = nil
		if owned and read(owned.key) == owned.value then
			key = owned.key
		else
			for i = 1, 8 do
				local slot = prefix .. i
				local current = read(slot)
				if
					not occupied[slot]
					and (current == nil or current == "")
					and read(slot) == current
				then
					key = slot
					break
				end
			end
		end
		if not key then
			error("InkDraftsFull", 0)
		end
		settings:SetSetting(key, value)
		assert(read(key) == value, "Could not verify ink draft")
		owned = { key = key, value = value, draft = draft }
	end

	local function clear(snapshot: Snapshot?)
		local target = snapshot or owned
		if not target then
			return
		end
		if read(target.key) == target.value then
			settings:SetSetting(target.key, "")
			assert(read(target.key) == "", "Could not remove ink draft")
		elseif snapshot then
			error("Ink draft changed", 0)
		end
		if target == owned then
			owned = nil
		end
	end

	return {
		list = list,
		write = write,
		-- Keep the verified slot in the recovery list when leaving this project.
		archive = function(
			files: Project.Files,
			main: string,
			active: string,
			project: string?,
			baseline: Project.Files?,
			renamedFrom: string?
		)
			write(files, main, active, project, baseline, renamedFrom)
			owned = nil
		end,
		clear = clear,
		restore = function(snapshot: Snapshot)
			assert(settings:GetSetting(snapshot.key) == snapshot.value, "Ink draft changed")
			owned = snapshot
		end,
	}
end
