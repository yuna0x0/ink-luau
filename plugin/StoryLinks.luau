--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Starter bindings are references. Never rewrite a game script to add one.
local History = game:GetService("ChangeHistoryService")
local Editor = game:GetService("ScriptEditorService")
local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local Setup = require(script.Parent.PlaceSetup)
local Language = require(script.Parent.core.Language)
local Noob = require(script.Parent.Noob)
local Stories = require(script.Parent.InkRoblox.Stories)
local Server = require(script.Parent.InkRoblox.Server)

local ink = require(script.Parent.InkRoblox.ink)

local Links = {}
export type Link = {
	source: ObjectValue,
	id: string,
	project: Instance?,
	prompt: Instance?,
	actor: Model?,
	reference: ObjectValue?,
}

-- Custom starters can opt into Server.group in their own scripts.
function Links.supported(handler: Script): boolean
	if
		not RunService:IsEdit()
		or handler:GetAttribute("InkStoryLinks") ~= 2
		or Setup.managedAncestor(handler)
		or not handler.Enabled
	then
		return false
	end
	local owner = handler:GetAttribute("InkStarterId")
	if type(owner) ~= "string" or owner == "" then
		return false
	end
	local found = false
	for _, child in handler:GetChildren() do
		if child.Name == "StoryLinks" then
			if
				found
				or not child:IsA("Folder")
				or child:GetAttribute("InkStarterId") ~= owner
				or Setup.managedAncestor(child)
			then
				return false
			end
			found = true
		end
	end
	local shared = game:GetService("ReplicatedStorage"):FindFirstChild("InkRoblox")
	local core = shared and shared:FindFirstChild("core")
	if not core or not core:FindFirstChild("GroupSave") then
		return false
	end
	local ok, matches = pcall(function()
		local expected = script.Parent.Starter.Server.Source:gsub("\r\n", "\n")
		return handler.Source:gsub("\r\n", "\n") == expected
			and Editor:GetEditorSource(handler):gsub("\r\n", "\n") == expected
	end)
	return ok and matches
end

function Links.list(handler: Script): { Link }
	local links: { Link } = {}
	local parent = handler:FindFirstChild("StoryLinks")
	if not parent or not parent:IsA("Folder") then
		return {}
	end
	for _, object in parent:GetChildren() do
		local id = object:GetAttribute("InkStoryId")
		if object:IsA("ObjectValue") and type(id) == "string" then
			local ref = object:FindFirstChild("Prompt")
			table.insert(links, {
				source = object,
				reference = if ref and ref:IsA("ObjectValue") then ref else nil,
				id = id,
				project = object.Value,
				prompt = if ref and ref:IsA("ObjectValue") then ref.Value else nil,
			})
		end
	end
	table.sort(links, function(a: Link, b: Link)
		return a.id < b.id
	end)
	return links
end

-- The original pair lives beside StoryLinks so single-story places keep their layout.
function Links.bindings(handler: Script): { Link }
	local links = Links.list(handler)
	local project, npc = handler:FindFirstChild("Project"), handler:FindFirstChild("NPC")
	if
		handler:GetAttribute("InkMainDetached") ~= true
		and project
		and project:IsA("ObjectValue")
		and npc
		and npc:IsA("ObjectValue")
	then
		local actor = npc.Value
		table.insert(links, 1, {
			id = "Main",
			source = project,
			reference = npc,
			project = project.Value,
			actor = if actor and actor:IsA("Model") then actor else nil,
			prompt = if actor then actor:FindFirstChildWhichIsA("ProximityPrompt", true) else nil,
		})
	end
	return links
end

function Links.selection(): ProximityPrompt?
	local items = Selection:Get()
	local item = items[1]
	if #items == 1 and item and item:IsA("ProximityPrompt") then
		return item
	end
	return nil
end

local function anchor(prompt: ProximityPrompt): BasePart?
	if not prompt.Enabled or not prompt:IsDescendantOf(workspace) then
		return nil
	end
	local part = prompt.Parent
	if part and part:IsA("Attachment") then
		part = part.Parent
	end
	if part and part:IsA("Model") then
		part = part.PrimaryPart
	end
	return if part and part:IsA("BasePart") and part.Anchored then part else nil
end

local function working(handler: Script, binding: Link): boolean
	local project, prompt = binding.project, binding.prompt
	if
		not project
		or Stories.locate(project) ~= project
		or not prompt
		or not prompt:IsA("ProximityPrompt")
		or not anchor(prompt)
	then
		return false
	end
	if
		not binding.actor
		and (
			binding.id == "Main"
			or not Server.validId(binding.id)
			or binding.source:GetAttribute("InkStarterId")
				~= handler:GetAttribute("InkStarterId")
		)
	then
		return false
	end
	local json = Stories.tryRead(project)
	if not json then
		return false
	end
	local ok = pcall(ink.Story.new, json)
	return ok
end

-- Deletion guidance and Unlink must agree on whether another story can run.
local function hasSurvivor(handler: Script, links: { Link }, source: ObjectValue): boolean
	for _, other in links do
		if other.source ~= source and working(handler, other) then
			return true
		end
	end
	return false
end

-- Explain a confirmed starter binding. Other references keep the storage warning.
export type Route = { handler: Script, links: boolean, removal: boolean }

function Links.deletionHint(project: Folder): (string?, Route?)
	local plan = Setup.existing()
	local handler = plan and plan.server
	if not plan or not handler then
		return nil, nil
	end
	local links = Links.bindings(handler)
	for _, binding in links do
		if binding.project ~= project then
			continue
		end
		local t = Language.text
		local starter = t("project") .. " > " .. t("starterSetup")
		if (plan.problem and not plan.missingTarget) or not Links.supported(handler) then
			return t("deleteStarterLocked", { starter = starter }), nil
		end
		local route = { handler = handler, links = not plan.missingTarget, removal = true }
		if plan.missingTarget then
			return t("starterLinks"), route
		end
		if #links == 1 then
			return t("deleteLastStory"), route
		end
		if not hasSurvivor(handler, links, binding.source) then
			return t("deleteNeedsStory"), route
		end
		route.removal = false
		return t("deleteLinkedStory", { unlink = t("unlinkStory") }), route
	end
	return nil, nil
end

-- Count once for the list. Check the actual story data again before detaching a link.
function Links.removable(
	handler: Script,
	links: { Link }
): ({ [ObjectValue]: boolean }, { [ObjectValue]: boolean })
	local active: { [ObjectValue]: boolean } = {}
	local count = 0
	for _, binding in links do
		if working(handler, binding) then
			count += 1
			active[binding.source] = true
		end
	end
	local allowed: { [ObjectValue]: boolean } = {}
	for _, binding in links do
		allowed[binding.source] = count > (if active[binding.source] then 1 else 0)
	end
	return allowed, active
end

-- Recheck the chosen project and the exact prompt at commit time.
function Links.check(handler: Script, project: Folder, prompt: ProximityPrompt?): (string?, string?)
	local plan = Setup.existing()
	if not plan or plan.server ~= handler or plan.problem or not Links.supported(handler) then
		return nil, "linkUnavailable"
	end
	if Stories.locate(project) ~= project or not Stories.tryRead(project) then
		return nil, "linkCompile"
	end
	if
		project == plan.story
		or (prompt and (not anchor(prompt) or (plan.npc and prompt:IsDescendantOf(plan.npc))))
	then
		return nil, "linkConflict"
	end
	local ids = { Main = true } :: { [string]: boolean }
	local parent = handler:FindFirstChild("StoryLinks")
	if parent then
		for _, child in parent:GetChildren() do
			ids[child.Name] = true
		end
	end
	for _, other in Links.list(handler) do
		if other.project == project or (prompt and other.prompt == prompt) then
			return nil, "linkConflict"
		end
		ids[other.id] = true
	end
	if Server.validId(project.Name) and not ids[project.Name] then
		return project.Name, nil
	end
	local n = 2
	while ids["Story" .. n] do
		n += 1
	end
	return "Story" .. n, nil
end

local function record(key: string, apply: () -> ()): string?
	local recording = History:TryBeginRecording("InkStoryLink", Language.text(key))
	if not recording then
		return "starterBusy"
	end
	local ok = pcall(apply)
	History:FinishRecording(
		recording,
		if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
	)
	return if ok then nil else "starterChanged"
end

-- Starter removal compares the complete generated reference tree before changing it.
function Links.reference(
	owner: string,
	id: string,
	project: Folder?,
	talk: ProximityPrompt?
): ObjectValue
	local link = Instance.new("ObjectValue")
	link.Name, link.Value = id, project
	link:SetAttribute("InkStoryId", id)
	link:SetAttribute("InkStarterId", owner)
	local target = Instance.new("ObjectValue")
	target.Name, target.Value, target.Parent = "Prompt", talk, link
	return link
end

local function origin(handler: Script): CFrame?
	for _, binding in Links.bindings(handler) do
		if binding.actor then
			return binding.actor:GetPivot()
		end
		local prompt = binding.prompt
		local part = prompt and prompt:IsA("ProximityPrompt") and anchor(prompt)
		if part then
			return part.CFrame
		end
	end
	return nil
end

function Links.add(
	handler: Script,
	project: Folder,
	prompt: ProximityPrompt?,
	expected: string
): string?
	local id, reason = Links.check(handler, project, prompt)
	if not id or id ~= expected then
		return reason or "starterChanged"
	end
	local model: Model? = nil
	local talk = prompt
	if not talk then
		local pivot = origin(handler)
		if not pivot then
			return "starterChanged"
		end
		local npc = Noob.create(Language.text("talk"), project.Name)
		Noob.placeBeside(npc, pivot, project.Name)
		model = npc
		talk = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
	end
	local link =
		Links.reference(handler:GetAttribute("InkStarterId") :: string, id, project, assert(talk))
	local failure = record("linkStory", function()
		if model then
			model.Parent = workspace
		end
		local parent = handler:FindFirstChild("StoryLinks")
		if not parent then
			parent = Instance.new("Folder")
			parent.Name = "StoryLinks"
			parent:SetAttribute("InkStarterId", handler:GetAttribute("InkStarterId"))
			parent.Parent = handler
		end
		link.Parent = parent
	end)
	if not failure and model then
		Selection:Set({ model })
	end
	return failure
end

local function plain(ref: ObjectValue): boolean
	return #ref:GetChildren() == 0 and not next(ref:GetAttributes()) and #ref:GetTags() == 0
end

-- Unlink and removal release the original pair in the caller's history recording.
function Links.release(project: Folder?, npc: Model?)
	for _, object in { project, npc } do
		object:SetAttribute("InkStarterId", nil)
		object:SetAttribute("InkStarter", nil)
	end
	if npc then
		npc:SetAttribute("InkTemplateVersion", nil)
	end
end

local function detach(handler: Script, link: Link, plan: Setup.Plan): string?
	local npc, project = plan.npc, plan.story
	local owner = handler:GetAttribute("InkStarterId")
	local target = link.reference
	if
		not npc
		or not project
		or not target
		or npc ~= link.actor
		or project ~= link.project
		or not plain(link.source)
		or not plain(target)
		or npc:GetAttribute("InkStarterId") ~= owner
		or project:GetAttribute("InkStarterId") ~= owner
		or npc:GetAttribute("InkStarter") ~= true
		or project:GetAttribute("InkStarter") ~= true
		or Setup.managedAncestor(npc)
		or Setup.managedAncestor(project)
	then
		return "starterChanged"
	end
	return record("unlinkStory", function()
		link.source.Value, target.Value = nil, nil
		handler:SetAttribute("InkMainDetached", true)
		Links.release(project, npc)
	end)
end

-- Only unlink the two references that were shown. Keep the project and character.
function Links.remove(handler: Script, link: Link): string?
	local parent = handler:FindFirstChild("StoryLinks")
	local source = link.source
	local ref = source:FindFirstChild("Prompt")
	local plan = Setup.existing()
	local owner = handler:GetAttribute("InkStarterId")
	if not plan or plan.problem or plan.server ~= handler or not Links.supported(handler) then
		return "starterChanged"
	end
	local found = false
	local links = Links.bindings(handler)
	for _, current in links do
		if current.source == source then
			found = current.reference == link.reference
				and current.id == link.id
				and current.project == link.project
				and current.prompt == link.prompt
				and current.actor == link.actor
			break
		end
	end
	if not found then
		return "starterChanged"
	elseif not hasSurvivor(handler, links, source) then
		return "linkRequired"
	elseif link.actor then
		return detach(handler, link, plan)
	end
	if
		source:GetAttribute("InkStarterId") ~= owner
		or not parent
		or source.Parent ~= parent
		or source.Name ~= link.id
		or source.Value ~= link.project
		or source:GetAttribute("InkStoryId") ~= link.id
		or #source:GetChildren() ~= 1
		or not ref
		or not ref:IsA("ObjectValue")
		or ref.Value ~= link.prompt
		or not plain(ref)
		or #source:GetTags() > 0
	then
		return "starterChanged"
	end
	for key in source:GetAttributes() do
		if key ~= "InkStarterId" and key ~= "InkStoryId" then
			return "starterChanged"
		end
	end
	return record("unlinkStory", function()
		source.Parent = nil
		if #parent:GetChildren() == 0 and #parent:GetTags() == 0 then
			for key in parent:GetAttributes() do
				if key ~= "InkStarterId" then
					return
				end
			end
			parent.Parent = nil
		end
	end)
end

return Links
