--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Reflection = game:GetService("ReflectionService")
local Checks = {}

local references: { [string]: { string } } = {}
local properties: { [string]: { string } } = {}

-- Cache the writable fields and references for each class in the place.
local function fields(class: string): { string }
	if properties[class] then
		return properties[class]
	end
	local list = {}
	local refs = {}
	for _, property in Reflection:GetPropertiesOfClass(class) do
		local name = property.Name
		if
			property.Permits.Read
			and property.Permits.Write
			and name ~= "Parent"
			and name ~= "Source"
		then
			table.insert(list, name)
			if property.Type.ScriptType == "Instance" then
				table.insert(refs, name)
			end
		end
	end
	references[class] = refs
	properties[class] = list
	return list
end

-- Library names and text are already covered by the release tree check.
function Checks.sameProperties(
	item: Instance,
	original: Instance,
	mapped: { [Instance]: Instance }?
): boolean
	for _, name in fields(item.ClassName) do
		if not mapped and (name == "Name" or (item:IsA("StringValue") and name == "Value")) then
			continue
		end
		local now = (item :: any)[name]
		local expected = (original :: any)[name]
		if mapped and typeof(expected) == "Instance" then
			expected = mapped[expected] or expected
		end
		if now ~= expected then
			return false
		end
	end
	return true
end

-- Stop at the first incoming reference or other dependency outside the removal.
function Checks.inUse<T>(
	items: { [Instance]: T },
	blocked: (Instance) -> boolean,
	allowed: ObjectValue?
): Instance?
	for _, service in
		{
			workspace,
			game:GetService("ServerStorage"),
			game:GetService("ReplicatedStorage"),
			game:GetService("ServerScriptService"),
			game:GetService("StarterPlayer"),
			game:GetService("StarterGui"),
			game:GetService("StarterPack"),
			game:GetService("ReplicatedFirst"),
			game:GetService("Lighting"),
			game:GetService("SoundService"),
			game:GetService("Teams"),
			game:GetService("TextChatService"),
		}
	do
		for _, obj in service:GetDescendants() do
			if items[obj] then
				continue
			end
			if blocked(obj) then
				return obj
			end
			local class = obj.ClassName
			if not references[class] then
				fields(class)
			end
			for _, key in references[class] do
				local ref = (obj :: any)[key]
				if ref and items[ref] and not (obj == allowed and key == "Value") then
					return obj
				end
			end
		end
	end
	return nil
end

return Checks
