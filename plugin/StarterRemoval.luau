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
local Server = require(script.Parent.InkRoblox.Server)
local Removal = {}

type Entry = { parent: Instance?, name: string, target: Instance?, targetName: string? }
export type Review = {
	roots: { Instance },
	items: { [Instance]: Entry },
	story: Folder?,
	npc: Model?,
	links: { Links.Link },
	id: string?,
}

local references: { [string]: { string } } = {}
local properties: { [string]: { string } } = {}

-- Check writable properties on the scripts and their complete reference trees.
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
			return false
		end
	end
	return true
end

-- Do not remove unknown children, including duplicate names.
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

local function shared(
	items: { [Instance]: Entry },
	story: Folder?,
	npc: Model?,
	id: string?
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
			-- A copy may have inherited the original installation's markers.
			if
				obj ~= story
				and obj ~= npc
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

-- Validate the generated links themselves. Their targets can be missing or unable to run.
local function expectLinks(
	server: Script,
	expected: Script,
	id: string?,
	links: { Links.Link }
): Instance?
	if #links == 0 then
		return nil
	end
	if not id then
		return server
	end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "StoryLinks", expected
	folder:SetAttribute("InkStarterId", id)
	local seen = { Main = true } :: { [string]: boolean }
	for _, link in links do
		local project, target = link.project, link.prompt
		if
			seen[link.id]
			or not Server.validId(link.id)
			or (project and not project:IsA("Folder"))
			or (target and not target:IsA("ProximityPrompt"))
		then
			return link.source
		end
		seen[link.id] = true
		Links.reference(id, link.id, project, target).Parent = folder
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
	if not server or not client or (plan.problem and not plan.missingTarget) then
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
	local links = Links.list(server)
	if (plan.detached and #links == 0) or (plan.missingTarget and not id) then
		return nil, server
	end
	for _, object in { story, npc } do
		if
			object:GetAttribute("InkStarter") ~= true
			or object:GetAttribute("InkStarterId") ~= id
		then
			return nil, object
		end
		local protected = Setup.managedAncestor(object)
		if protected then
			return nil, protected
		end
	end
	local expectedServer, expectedClient = Setup.scripts(id, locale, story, npc)
	if not plan.detached then
		expectedServer:SetAttribute("InkMainDetached", nil)
	end
	local invalid = expectLinks(server, expectedServer, id, links)
	if invalid then
		return nil, invalid
	end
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
	local roots: { Instance } = { server, client }
	local mapped: { [Instance]: Instance } = {}
	for index, original in { expectedServer, expectedClient } do
		local item = roots[index]
		local owner = Setup.managedAncestor(item)
		if owner then
			return nil, owner
		end
		if not pair(item, original, mapped) then
			return nil, item
		end
	end
	local items: { [Instance]: Entry } = {}
	for original, item in mapped do
		if not clean(item, original, mapped) then
			return nil, item
		end
		local target = if item:IsA("ObjectValue") then item.Value else nil
		items[item] = {
			parent = item.Parent,
			name = item.Name,
			target = target,
			targetName = if target then target.Name else nil,
		}
	end
	local used = shared(items, story, npc, id)
	if used then
		return nil, used
	end
	return {
		roots = roots,
		items = items,
		story = story,
		links = Links.bindings(server),
		npc = npc,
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
		or fresh.npc ~= review.npc
		or fresh.id ~= review.id
	then
		return false, "removeBlocked"
	end
	for item, old in review.items do
		local now = fresh.items[item]
		if
			not now
			or now.parent ~= old.parent
			or now.name ~= old.name
			or now.target ~= old.target
			or now.targetName ~= old.targetName
		then
			return false, "removeBlocked"
		end
	end
	for item in fresh.items do
		if not review.items[item] then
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
		Links.release(fresh.story, fresh.npc)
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
