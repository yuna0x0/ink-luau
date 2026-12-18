--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editor = game:GetService("ScriptEditorService")
local History = game:GetService("ChangeHistoryService")
local Reflection = game:GetService("ReflectionService")
local RunService = game:GetService("RunService")
local Language = require(script.Parent.core.Language)
local Setup = require(script.Parent.PlaceSetup)
local Links = require(script.Parent.StoryLinks)
local Removal = {}

type Entry = { parent: Instance?, name: string }
export type Review = {
	roots: { Instance },
	items: { [Instance]: Entry },
	story: Folder,
	pivot: CFrame?,
	scriptsOnly: boolean,
	prompt: ProximityPrompt,
	id: string?,
}

local references: { [string]: { string } } = {}
local properties: { [string]: { string } } = {}

-- Compare writable properties, including colors and sizes that Studio saves through aliases.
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
			and name ~= "WorldPivot"
			and name ~= "Orientation"
			and not (name == "Rotation" and class == "Part")
			and name ~= "Position"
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

local function clean(item: Instance, original: Instance, mapped: { [Instance]: Instance }): boolean
	if not item.Archivable or item.ClassName ~= original.ClassName then
		return false
	end
	if
		(item:IsA("Script") or item:IsA("ModuleScript"))
		and (original:IsA("Script") or original:IsA("ModuleScript"))
	then
		if
			Editor:FindScriptDocument(item)
			or item.Source ~= original.Source
			or Editor:GetEditorSource(item) ~= original.Source
		then
			return false
		end
		if
			item:IsA("Script")
			and original:IsA("Script")
			and item.RunContext ~= original.RunContext
		then
			return false
		end
	end
	local attrs = original:GetAttributes()
	for key, value in item:GetAttributes() do
		if attrs[key] ~= value then
			return false
		end
		attrs[key] = nil
	end
	if next(attrs) or #item:GetTags() ~= #original:GetTags() then
		return false
	end
	for _, tag in original:GetTags() do
		if not item:HasTag(tag) then
			return false
		end
	end
	for _, name in fields(item.ClassName) do
		local now = (item :: any)[name]
		local expected = (original :: any)[name]
		if typeof(expected) == "Instance" then
			expected = mapped[expected] or expected
		end
		if now ~= expected then
			if typeof(now) ~= "CFrame" or not (now :: CFrame):FuzzyEq(expected, 0.0001) then
				return false
			end
		end
	end
	return true
end

-- The complete subtree must match, even if a child has the same name as a generated part.
local function pair(item: Instance, original: Instance, mapped: { [Instance]: Instance }): boolean
	if
		not item
		or item.ClassName ~= original.ClassName
		or #item:GetChildren() ~= #original:GetChildren()
	then
		return false
	end
	mapped[original] = item
	for _, child in original:GetChildren() do
		local found = item:FindFirstChild(child.Name)
		if not found or not pair(found, child, mapped) then
			return false
		end
	end
	return true
end

local function shared(items: { [Instance]: Entry }, story: Folder, id: string?): Instance?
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
			-- A copy may have inherited the original installation's markers.
			if
				obj ~= story
				and obj:GetAttribute("InkStarter") == true
				and obj:GetAttribute("InkStarterId") == id
			then
				return obj
			end
			local class = obj.ClassName
			if not references[class] then
				fields(class)
			end
			for _, key in references[class] do
				local ref = (obj :: any)[key]
				if ref and items[ref] then
					return obj
				end
			end
		end
	end
	return nil
end

local function inspect(): (Review?, Instance?)
	if not RunService:IsEdit() then
		return nil, nil
	end
	local plan = Setup.existing()
	if not plan then
		return nil, nil
	end
	local npc, server, client, story = plan.npc, plan.server, plan.client, plan.story
	if not server or not client or plan.problem then
		return nil, nil
	end
	local locale = server:GetAttribute("InkLocale")
	if type(locale) ~= "string" or not Language.all[locale] then
		return nil, server
	end
	local id = server:GetAttribute("InkStarterId")
	if id ~= nil and (type(id) ~= "string" or id == "") then
		return nil, server
	end
	local prompt: ProximityPrompt
	local roots: { Instance } = { server, client }
	local originals: { Instance } = {}
	local expectedServer: Script
	local expectedClient: LocalScript
	if plan.detached then
		local remaining = Links.list(server)
		local last = remaining[1]
		if
			not id
			or #remaining ~= 1
			or not last
			or not last.project
			or not last.project:IsA("Folder")
			or not last.prompt
			or not last.prompt:IsA("ProximityPrompt")
		then
			return nil, server
		end
		story, prompt = last.project, last.prompt
		expectedServer, expectedClient = Setup.scripts(id, locale, nil, nil)
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "StoryLinks", expectedServer
		folder:SetAttribute("InkStarterId", id)
		Links.reference(id, last.id, story, prompt).Parent = folder
		originals = { expectedServer, expectedClient }
	else
		if
			not npc
			or not story
			or story:GetAttribute("InkStarter") ~= true
			or story:GetAttribute("InkStarterId") ~= id
		then
			return nil, nil
		end
		local protected = Setup.managedAncestor(story)
		if protected then
			return nil, protected
		end
		local talk = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
		if not talk then
			return nil, npc
		end
		prompt = talk
		local known = false
		for _, language in Language.all do
			if language.talk == prompt.ActionText then
				known = true
				break
			end
		end
		if not known then
			return nil, prompt
		end
		local expectedNpc: Model
		expectedNpc, expectedServer, expectedClient =
			Setup.template(story, prompt.ActionText, id, locale)
		expectedNpc:PivotTo(npc:GetPivot())
		table.insert(roots, 1, npc)
		originals = { expectedNpc, expectedServer, expectedClient }
	end
	local items: { [Instance]: Entry } = {}
	assert(story)
	local link = server:FindFirstChild("Debugger")
	if not link or not link:IsA("ObjectValue") then
		return nil, server
	end
	local debugger = link.Value
	if
		debugger
		and (
			not debugger:IsA("ModuleScript")
			or debugger:GetAttribute("InkLibrary") ~= "InkDebugger"
		)
	then
		return nil, link
	end
	local expectedLink = assert(expectedServer:FindFirstChild("Debugger")) :: ObjectValue
	expectedLink.Value = debugger
	local mapped: { [Instance]: Instance } = {}
	for i, expected in originals do
		local item = roots[i]
		if not pair(item, expected, mapped) then
			return nil, item
		end
		local owner = Setup.managedAncestor(item)
		if owner then
			return nil, owner
		end
	end
	for expected, item in mapped do
		if not clean(item, expected, mapped) then
			return nil, item
		end
		items[item] = { parent = item.Parent, name = item.Name }
	end
	local used = shared(items, story, id)
	if used then
		return nil, used
	end
	return {
		roots = roots,
		items = items,
		story = story,
		pivot = if npc then npc:GetPivot() else nil,
		prompt = prompt,
		scriptsOnly = plan.detached == true,
		id = id,
	},
		nil
end

-- No removal action is available when Studio cannot verify the originals.
function Removal.review(): (Review?, Instance?)
	local ok, review, blocked = pcall(inspect)
	if not ok then
		return nil, nil
	end
	return review, blocked
end

-- Revalidate identities as well as content. Closing the dialog does not change the place.
function Removal.apply(review: Review): (boolean, string?)
	local fresh = Removal.review()
	if
		not fresh
		or fresh.story ~= review.story
		or fresh.id ~= review.id
		or fresh.prompt ~= review.prompt
		or fresh.pivot ~= review.pivot
	then
		return false, "removeBlocked"
	end
	for item, old in review.items do
		local now = fresh.items[item]
		if not now or now.parent ~= old.parent or now.name ~= old.name then
			return false, "removeBlocked"
		end
	end
	local recording = History:TryBeginRecording("InkRemoveStarter", Language.text("removeStarter"))
	if not recording then
		return false, "busy"
	end
	local ok = pcall(function()
		for _, root in fresh.roots do
			root.Parent = nil
		end
		if not fresh.scriptsOnly then
			fresh.story:SetAttribute("InkStarter", nil)
			fresh.story:SetAttribute("InkStarterId", nil)
		end
	end)
	History:FinishRecording(
		recording,
		if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
	)
	if not ok then
		return false, "removeBlocked"
	end
	return true, nil
end

return Removal
