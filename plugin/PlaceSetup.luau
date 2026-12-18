--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local History = game:GetService("ChangeHistoryService")
local Replicated = game:GetService("ReplicatedStorage")
local Server = game:GetService("ServerScriptService")
local StorageService = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local PlayerScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local StudioScripts = game:GetService("ScriptEditorService")
local Language = require(script.Parent.core.Language)
local Libraries = require(script.Parent.Libraries)
local Noob = require(script.Parent.Noob)
local Project = require(script.Parent.core.Project)
local Storage = require(script.Parent.Storage)
local template = script.Parent.Starter
local Setup = {}

local templateVersion = template:GetAttribute("InkTemplateVersion") :: string

export type Plan = {
	mode: string,
	libraryVersion: string,
	library: Instance?,
	debugger: Instance?,
	skipDebugger: boolean?,
	story: Folder?,
	npc: Model?,
	detached: boolean?,
	missingTarget: boolean?,
	server: Script?,
	client: LocalScript?,
	storyName: string?,
	legacy: StringValue?,
	source: string?,
	handler: Script?,
	problem: string?,
	installedVersion: string?,
	conflictAt: Instance?,
}

local function unique(parent: Instance, name: string): Instance?
	local found: Instance?
	for _, item in parent:GetChildren() do
		if item.Name == name then
			if found then
				return nil
			end
			found = item
		end
	end
	return found
end

local function fingerprint(source: string): string
	local hash = game:GetService("EncodingService")
		:ComputeStringHash(string.gsub(source, "\r\n", "\n"), Enum.HashAlgorithm.Sha256)
	local hex = string.gsub(hash, ".", function(byte)
		return string.format("%02x", string.byte(byte))
	end)
	return hex
end

-- Only the unedited release has a known entry point and preview balance.
local function preview(source: string): string
	if
		fingerprint(source) ~= "296af625414c4d51a21e94e9fd18d1660fe2ec78a3ade7b492daa45fbee2787e"
	then
		return source
	end
	local story = string.gsub(source, "\r\n", "\n")
	story = string.gsub(
		story,
		"\n=== captain ===",
		"\n+ [Captain] -> captain\n+ [Clerk] -> clerk\n\n=== captain ===",
		1
	)
	return (string.gsub(story, "~ return 10", "~ return 5", 1))
end

-- Never replace a modified or open server script.
local function original(handler: Script): boolean
	local source = handler.Source
	return not StudioScripts:FindScriptDocument(handler)
		and StudioScripts:GetEditorSource(handler) == source
		and fingerprint(source)
			== "b1b0a03074971f58cb7d87988bffcd4f5a5bcb5e97d9d7a08f1d76a424331f2e"
end

-- Renaming a starter script does not detach it from this place.
local function starter(parent: Instance, class: string): (Instance?, boolean)
	local found: Instance?
	for _, item in parent:GetDescendants() do
		if item:IsA(class) and item:GetAttribute("InkStarter") == true then
			if found then
				return nil, true
			end
			found = item
		end
	end
	return found, false
end

-- Only offer setup when the place has no ink content. This check never reads source.
function Setup.canOffer(): boolean
	if
		not RunService:IsEdit()
		or Storage.validateName("Hello")
		or Server:FindFirstChild("InkDebugger")
		or Server:FindFirstChild("InkDialogue")
		or PlayerScripts:FindFirstChild("InkDialogue")
		or workspace:FindFirstChild("Noob")
		or Replicated:FindFirstChild("InkRoblox")
	then
		return false
	end
	return not Libraries.present(function(item)
		return item:GetAttribute("InkStarter") == true or item:GetAttribute("InkProject") == true
	end)
end

-- Choose the appropriate menu label without reading any scripts.
function Setup.isFerry(): boolean
	if starter(Server, "Script") or starter(PlayerScripts, "LocalScript") then
		return false
	end
	for _, folder in Storage.projects() do
		if folder:GetAttribute("InkFerry") == true then
			return true
		end
	end
	local legacy = unique(StorageService, "ferry")
	local handler = unique(Server, "Server")
	return legacy ~= nil
		and legacy:IsA("StringValue")
		and handler ~= nil
		and handler:IsA("Script")
		and Replicated:FindFirstChild("InkRoblox") ~= nil
end

-- Follow explicit references only. A customized server can use other NPCs or story paths.
function Setup.existing(): Plan?
	local scripts, duplicateServer = starter(Server, "Script")
	local client, duplicateClient = starter(PlayerScripts, "LocalScript")
	if not (scripts or client or duplicateServer or duplicateClient) then
		return nil
	end
	local plan: Plan = { mode = "existing", libraryVersion = Libraries.latest }
	local stories, conflict = Storage.root()
	plan.server = scripts :: Script?
	plan.client = client :: LocalScript?
	local project = scripts and unique(scripts, "Project")
	local npc = scripts and unique(scripts, "NPC")
	local folder = if project and project:IsA("ObjectValue") then project.Value else nil
	local model = if npc and npc:IsA("ObjectValue") then npc.Value else nil
	if
		stories
		and stories:IsA("Folder")
		and folder
		and folder:IsA("Folder")
		and folder.Parent == stories
		and Storage.locate(folder) == folder
	then
		plan.story = folder
	end
	if model and model:IsA("Model") and model:IsDescendantOf(workspace) then
		plan.npc = model
	end
	local detached = scripts and scripts:GetAttribute("InkMainDetached") == true
	local links = scripts and unique(scripts, "StoryLinks")
	plan.detached = detached == true
	local valid = if detached
		then scripts and scripts:GetAttribute("InkStoryLinks") == 2 and project and project:IsA(
			"ObjectValue"
		) and not folder and npc and npc:IsA("ObjectValue") and not model and links and links:IsA(
			"Folder"
		)
		else plan.story and plan.npc and plan.npc:FindFirstChildWhichIsA(
			"ProximityPrompt",
			true
		)
	if
		conflict
		or not client
		or not scripts
		or scripts:GetAttribute("InkStarterId") ~= client:GetAttribute("InkStarterId")
		or not unique(Replicated, "InkRoblox")
	then
		plan.problem = if conflict then "rootFolder" else "setupConflict"
	elseif not valid then
		plan.problem = "setupConflict"
		-- Missing targets may still leave a complete, verifiable pair of starter scripts.
		plan.missingTarget = not detached
			and project ~= nil
			and project:IsA("ObjectValue")
			and npc ~= nil
			and npc:IsA("ObjectValue")
			and (not folder or folder == plan.story)
			and (not model or model == plan.npc)
	end
	return plan
end

-- The review is a snapshot. An install always checks the target again.
function Setup.inspect(entries: { Libraries.Entry }): Plan
	local existing = Setup.existing()
	if existing then
		return existing
	end
	local plan: Plan = { mode = "new", libraryVersion = Libraries.latest }
	local stories, conflict = Storage.root()
	if conflict then
		plan.problem = "rootFolder"
		return plan
	end
	local projects = Storage.projects()
	for _, folder in projects do
		if folder:GetAttribute("InkFerry") == true then
			plan.story = folder
			plan.mode = "ferry"
			return plan
		end
	end
	local legacy = unique(StorageService, "ferry")
	local handler = unique(Server, "Server")
	if
		legacy
		and legacy:IsA("StringValue")
		and handler
		and handler:IsA("Script")
		and Replicated:FindFirstChild("InkRoblox")
	then
		plan.mode = "migrate"
		plan.legacy = legacy
		plan.source = legacy.Value
		plan.handler = handler
		local ok, matches = pcall(original, handler)
		if
			not ok
			or not matches
			or #legacy:GetChildren() > 0
			or Storage.validateName("Ferry")
			or handler:FindFirstChild("FerryProject")
			or handler:FindFirstChildOfClass("PackageLink")
			or handler:GetAttribute("InkExternal")
			or handler:GetAttribute("InkManaged") == false
			or handler:GetAttribute("InkCustom") == true
		then
			plan.problem = "setupConflict"
		end
		return plan
	end
	local name = "Hello"
	local suffix = 1
	while
		stories
		and stories:FindFirstChild(name)
		and Storage.locate(stories:FindFirstChild(name))
	do
		suffix += 1
		name = "Hello " .. tostring(suffix)
	end
	plan.storyName = name
	if not RunService:IsEdit() then
		plan.problem = "starterEdit"
		return plan
	end
	-- A detached character or story can still be part of an existing starter.
	for _, project in projects do
		if project:GetAttribute("InkStarter") == true then
			plan.problem, plan.conflictAt = "starterPartial", project
			return plan
		end
	end
	for _, item in workspace:GetDescendants() do
		if item:IsA("Model") and item:GetAttribute("InkStarter") == true then
			plan.problem, plan.conflictAt = "starterPartial", item
			return plan
		end
	end
	local previous = workspace:FindFirstChild("Noob")
	local occupied = Server:FindFirstChild("InkDialogue")
		or PlayerScripts:FindFirstChild("InkDialogue")
		or (if previous and not previous:IsA("Model") then previous else nil)
	if Storage.validateName(name) then
		occupied = (stories and stories:FindFirstChild(name)) or stories
	end
	if occupied then
		plan.problem, plan.conflictAt = "starterOccupied", occupied
		return plan
	end

	-- Skip optional tooling when a game already has a different debugger.
	local debugger = unique(Server, "InkDebugger")
	for _, entry in entries do
		if entry.kind == "InkDebugger" then
			if
				entry.root == debugger
				and entry.state == "managed"
				and Libraries.debugMode(entry.root)
			then
				plan.debugger = entry.root
			else
				plan.skipDebugger = true
			end
		end
	end
	if Server:FindFirstChild("InkDebugger") and not plan.debugger then
		plan.skipDebugger = true
	end
	if plan.skipDebugger then
		plan.debugger = nil
	end
	local library = Replicated:FindFirstChild("InkRoblox")
	local found: Libraries.Entry? = nil
	for _, entry in entries do
		if entry.kind == "InkRoblox" then
			if found then
				plan.problem = "starterCopies"
				return plan
			end
			found = entry
		end
	end
	if library and (not found or found.root ~= library or not unique(Replicated, "InkRoblox")) then
		plan.problem, plan.conflictAt = "starterOccupied", library
	elseif found then
		if found.state == "external" then
			plan.problem = "starterExternal"
		elseif found.state == "custom" then
			plan.problem = "starterCustom"
		elseif found.state == "incomplete" then
			plan.problem = "starterIncomplete"
		elseif found.state ~= "managed" and found.state ~= "unmanaged" then
			plan.problem = "starterUnverified"
		elseif found.root ~= library then
			plan.problem = "starterLocation"
		elseif found.version ~= plan.libraryVersion then
			plan.problem, plan.installedVersion = "starterVersion", found.version
		else
			plan.library = found.root
		end
	end
	return plan
end

local function link(scriptObject: Instance, name: string, target: Instance?)
	local ref = Instance.new("ObjectValue")
	ref.Name, ref.Value = name, target
	ref.Parent = scriptObject
end

-- Start just beyond the spawn, facing the player. A blank place needs a floor.
local function position(model: Model)
	local spawnPoint = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local origin = if spawnPoint then spawnPoint.Position else Vector3.zero
	local offset = if spawnPoint then spawnPoint.CFrame.LookVector else -Vector3.zAxis
	local point = origin + offset * 8
	local hit = workspace:Raycast(point + Vector3.yAxis * 6, Vector3.yAxis * -64)
	local floor = if hit then hit.Position.Y else origin.Y
	local pivot = Vector3.new(point.X, floor + 3, point.Z)
	model:PivotTo(CFrame.lookAt(pivot, Vector3.new(origin.X, pivot.Y, origin.Z)))
end

local function mark(object: Instance, id: string?)
	object:SetAttribute("InkStarterId", id)
	object:SetAttribute("InkStarter", true)
	object:SetAttribute("InkTemplateVersion", templateVersion)
end

-- Once Main is unlinked, the starter owns only its scripts and their references.
function Setup.scripts(id: string?, locale: string?, story: Folder?, npc: Model?)
	local server = template.Server:Clone()
	local client = template.Client:Clone()
	mark(server, id)
	mark(client, id)
	server:SetAttribute("InkLocale", locale or Language.locale())
	if not story and not npc then
		server:SetAttribute("InkMainDetached", true)
	end
	link(server, "Debugger", nil)
	link(server, "Project", story)
	link(server, "NPC", npc)
	server.Name, client.Name = "InkDialogue", "InkDialogue"
	server.Enabled, client.Enabled = true, true
	return server, client
end

-- Build a detached copy for installation or comparison with a previous installation.
function Setup.template(story: Folder, talk: string, id: string?, locale: string?)
	local npc = Noob.create(talk, "Noob")
	mark(npc, id)
	local server, client = Setup.scripts(id, locale, story, npc)
	return npc, server, client
end

-- Starter links and saved projects respect the same package and ownership markers.
Setup.managedAncestor = Storage.managedAncestor

-- Only offer the shortcut for an explicitly linked, editable debugger.
function Setup.debugger(handler: Script): Instance?
	local link = unique(handler, "Debugger")
	local debugger = if link and link:IsA("ObjectValue") then link.Value else nil
	if debugger and Libraries.debugMode(debugger) then
		return debugger
	end
	return nil
end

local function install(plan: Plan, story: Folder): Model
	local id = game:GetService("HttpService"):GenerateGUID(false)
	local npc, server, client = Setup.template(story, Language.text("talk"), id)
	story:SetAttribute("InkStarter", true)
	story:SetAttribute("InkStarterId", id)
	if not plan.library then
		Libraries.create("InkRoblox").Parent = Replicated
	end
	if not plan.skipDebugger then
		local debugger = plan.debugger or Libraries.create("InkDebugger")
		if not plan.debugger then
			debugger.Parent = Server
		end
		local object = assert(server:FindFirstChild("Debugger")) :: ObjectValue
		object.Value = debugger
	end
	local empty = true
	for _, item in workspace:GetDescendants() do
		if item:IsA("BasePart") and not item:IsA("Terrain") then
			empty = false
			break
		end
	end
	if empty and not workspace:Raycast(Vector3.new(0, 30, 0), Vector3.new(0, -100, 0)) then
		local floor = Instance.new("Part")
		floor.Name = "InkPlatform"
		floor:SetAttribute("InkStarterPlatform", true)
		floor.Size = Vector3.new(32, 1, 32)
		floor.Position = Vector3.new(0, -0.5, 0)
		floor.Anchored = true
		floor.TopSurface = Enum.SurfaceType.Smooth
		floor.Parent = workspace
	end
	local previous = workspace:FindFirstChild("Noob")
	if previous and previous:IsA("Model") then
		Noob.placeBeside(npc, previous:GetPivot(), "Noob")
	else
		position(npc)
	end
	npc.Parent = workspace
	server.Parent = Server
	client.Parent = PlayerScripts
	return npc
end

-- Keep the loose StringValue as a backup. Link the game to the saved project.
local function migrate(handler: Script, story: Folder)
	local from = assert((string.find(handler.Source, "-- A story saved", 1, true)))
	local to = assert((string.find(handler.Source, "-- Data stores", from, true)))
	local header = string.sub(handler.Source, 1, from - 1)
	header = string.gsub(header, "local ServerStorage = [^\n]+\n", "", 1)
	header = string.gsub(header, "local ink = [^\n]+\n", "", 1)
	local newSource = header
		.. 'local project = (script:WaitForChild("FerryProject") :: ObjectValue).Value\n'
		.. "local story = require(InkRoblox.Stories).read(assert(project))\n\n"
		.. string.sub(handler.Source, to)
	story:SetAttribute("InkFerry", true)
	link(handler, "FerryProject", story)
	assert(original(handler))
	handler.Source = newSource
end

-- Install the reviewed template or convert a legacy example in one undo step.
function Setup.apply(ink: any, plan: Plan): (Folder?, Model?, string?)
	if
		plan.problem
		or (plan.mode ~= "migrate" and plan.mode ~= "new")
		or not RunService:IsEdit()
	then
		return nil, nil, "setupConflict"
	end
	local legacy = plan.mode == "migrate"
	local main = if legacy then "ferry.ink" else "main.ink"
	local files =
		{ [main] = if plan.source then preview(plan.source) else Language.text("helloStory") }
	local output = Project.compile(ink, files, main)
	if not output.json then
		return nil, nil, "setupConflict"
	end
	local project = Storage.prepare(
		if legacy then "Ferry" else plan.storyName or "Hello",
		files,
		main,
		output.json
	)
	local fresh = Setup.inspect(Libraries.scan())
	if
		fresh.problem
		or fresh.mode ~= plan.mode
		or (fresh.storyName or "Hello") ~= (plan.storyName or "Hello")
		or fresh.library ~= plan.library
		or fresh.debugger ~= plan.debugger
		or fresh.skipDebugger ~= plan.skipDebugger
		or fresh.libraryVersion ~= plan.libraryVersion
		or fresh.handler ~= plan.handler
		or fresh.legacy ~= plan.legacy
		or fresh.source ~= plan.source
	then
		return nil, nil, "setupConflict"
	end
	local recording = History:TryBeginRecording(
		"InkSetup",
		Language.text(if legacy then "migrateAction" else "starterAction")
	)
	if not recording then
		return nil, nil, "busy"
	end
	local npc: Model?
	local ok = pcall(function()
		project.Parent = Storage.ensureRoot()
		if fresh.handler then
			migrate(fresh.handler, project)
		else
			npc = install(fresh, project)
		end
	end)
	History:FinishRecording(
		recording,
		if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
	)
	if not ok then
		return nil, nil, "libraryFailed"
	end
	return project, npc, nil
end

return Setup
