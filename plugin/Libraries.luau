--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Encoding = game:GetService("EncodingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScripts = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local ScriptEditor = game:GetService("ScriptEditorService")
local Dependencies = require(script.Parent.core.Dependencies)
local Language = require(script.Parent.core.Language)
local PlaceHistory = require(script.Parent.PlaceHistory)

local Health = require(script.Parent.LibraryHealth)
local Libraries = {}

export type Entry = {
	kind: string,
	root: Instance,
	path: string,
	version: string?,
	state: string,
	manager: string?,
	bundled: boolean,
	health: Health.Report?,
	custom: boolean?,
	repairable: boolean?,
}

local templates: { [string]: Instance } = {
	InkRoblox = script.Parent.InkRoblox,
	ink = script.Parent.InkRoblox.ink,
	InkDebugger = script.Parent.InkDebugger,
}
local latest = templates.InkRoblox:GetAttribute("InkVersion") :: string

-- All three libraries share a release. InkStudio has its own version.
Libraries.latest = latest
Libraries.kinds = table.freeze({ "InkRoblox", "ink", "InkDebugger" })

-- Server-only tooling is never installed under ReplicatedStorage.
function Libraries.destination(kind: string): Instance
	return if kind == "InkDebugger" then ServerScripts else ReplicatedStorage
end

local function mark(root: Instance, kind: string, version: string)
	root:SetAttribute("InkLibrary", kind)
	root:SetAttribute("InkVersion", version)
	root:SetAttribute("InkManaged", true)
end

-- SHA-256 of released model trees. Package sources can omit the model license.
local releases: { [string]: { [string]: string } } = {
	InkDebugger = {
		["aaeda0c1a16cb45752ab2a4d9b4b32289bf45507aeea617ba855402f6c1c3e36"] = "0.2.0",
	},
	ink = {
		["286b00619f33b4559ea6eedddeb196829ddc0c501b36787b2cedbd592aa67322"] = "0.1.0",
		["3a224b7e27b38fb16b9671f0a05c9a4a0782f23210b99f57e43ae1e166af2888"] = "0.2.0",
	},
	InkRoblox = {
		["be6448f3533a0e2c28988164a722b653bc2e2773f95bbc2153ec0f4459f0c28f"] = "0.1.0",
		["a7129ff177aee507c56b0bcf6a04940492e9f8a078649e1207566c19f221f0fd"] = "0.2.0",
	},
}
local packages: { [string]: { [string]: string } } = {
	InkDebugger = {},
	ink = {
		["2ebc2806b3a072ba095a06970d58eb03ee66a7e462228afd7b20c8af19a5602f"] = "0.1.0",
		["1a0953fa26cb4a93fb1e230aff3d48d9500fc1c3ee3dc0b74714f7b63e628974"] = "0.2.0",
	},
	InkRoblox = {
		["36b6383f5dc96f995c30462e7fe716c807d9163c2d2ffb98c1362f65f0622ea0"] = "0.1.0",
		["3a31d660840cef2b068bb609812c3ee0c5ff45c9c23a8ec8ecda53debc26f0c3"] = "0.2.0",
	},
}

-- The 0.2.1 models have the same fingerprints as 0.2.0.
local function matchesRelease(release: string?, version: string): boolean
	return release == version or (release == "0.2.0" and version == "0.2.1")
end

local function predecessor(kind: string, version: string?): boolean
	if not version or version == latest then
		return false
	end
	for _, known in releases[kind] do
		if matchesRelease(known, version) then
			return true
		end
	end
	return false
end

local function sameText(a: string, b: string): boolean
	return a == b or string.gsub(a, "\r\n", "\n") == string.gsub(b, "\r\n", "\n")
end

local function fingerprint(root: Instance, kind: string): string
	local output = {}
	local function field(value: string)
		table.insert(output, tostring(#value) .. ":")
		table.insert(output, value)
	end
	local function visit(node: Instance)
		field(node.ClassName)
		field(if node == root then kind else node.Name)
		if node:IsA("ModuleScript") or node:IsA("LocalScript") then
			if node:IsA("LocalScript") then
				field(tostring(node.Enabled))
			end
			local source = node.Source
			assert(sameText(source, ScriptEditor:GetEditorSource(node)), "Pending edits")
			field((string.gsub(source, "\r\n", "\n")))
		elseif node:IsA("StringValue") then
			field((string.gsub(node.Value, "\r\n", "\n")))
		end
		local children = node:GetChildren()
		table.sort(children, function(a: Instance, b: Instance)
			return a.Name < b.Name
		end)
		field(tostring(#children))
		for _, child in children do
			visit(child)
		end
	end
	visit(root)
	local digest = Encoding:ComputeStringHash(table.concat(output), Enum.HashAlgorithm.Sha256)
	local hex = string.gsub(digest, ".", function(byte)
		return string.format("%02x", string.byte(byte))
	end)
	return hex
end

local function stamp(root: Instance, kind: string)
	mark(root, kind, latest)
	if kind == "InkRoblox" then
		mark(assert(root:FindFirstChild("ink")), "ink", latest)
	end
end

local function localize(root: Instance)
	local locale = root:GetAttribute("InkLocale")
	local lang = if type(locale) == "string" then Language.all[locale] else nil
	if not lang then
		locale = Language.locale()
		lang = Language.all[locale]
	end
	root:SetAttribute("InkLocale", locale)
	local panel = assert(root:FindFirstChild("Panel"))
	for key in assert(templates.InkDebugger:FindFirstChild("Panel")):GetAttributes() do
		panel:SetAttribute(key, lang[key])
	end
end

-- Return a detached copy of the build shipped with InkStudio.
function Libraries.create(kind: string): Instance
	local copy = assert(templates[kind], "Unknown library"):Clone()
	stamp(copy, kind)
	if kind == "InkDebugger" then
		localize(copy)
	end
	return copy
end

-- Never execute place code. Both stored and pending Studio edits must match.
local function matches(actual: Instance, expected: Instance, packageSource: boolean): boolean
	if actual.ClassName ~= expected.ClassName then
		return false
	end
	if actual:IsA("ModuleScript") or actual:IsA("LocalScript") then
		if actual:IsA("LocalScript") and actual.Enabled ~= (expected :: LocalScript).Enabled then
			return false
		end
		local source = if expected:IsA("LocalScript")
			then expected.Source
			else (expected :: ModuleScript).Source
		if
			not sameText(actual.Source, source)
			or not sameText(ScriptEditor:GetEditorSource(actual), source)
		then
			return false
		end
	elseif
		actual:IsA("StringValue") and not sameText(actual.Value, (expected :: StringValue).Value)
	then
		return false
	end
	local count = 0
	for _, child in expected:GetChildren() do
		local item = actual:FindFirstChild(child.Name)
		if not item and packageSource and child.Name == "LICENSE" then
			continue
		end
		if not item or not matches(item, child, packageSource) then
			return false
		end
		count += 1
	end
	return #actual:GetChildren() == count
end

local function identify(root: Instance, kind: string, external: boolean): string?
	local ok, equal = pcall(matches, root, templates[kind], external)
	if not ok then
		return nil
	end
	local declared = root:GetAttribute("InkVersion")
	if equal and (declared == nil or declared == latest) then
		return latest
	end
	local readable, hash = pcall(fingerprint, root, kind)
	local release: string? = nil
	if readable and type(hash) == "string" then
		release = releases[kind][hash] or (if external then packages[kind][hash] else nil)
	end
	-- Use the label to distinguish releases only after checking the tree.
	if type(declared) == "string" and matchesRelease(release, declared) then
		return declared
	end
	return if equal then latest else release
end

local function provider(root: Instance, bundled: boolean?): (boolean, string?, string?)
	local item: Instance? = root
	local external = false
	local previous: Instance? = nil
	while item and item ~= game do
		local name = item.Name
		if item:FindFirstChildOfClass("PackageLink") then
			return true, "Roblox", nil
		elseif name == "_Index" or string.match(name, "^yuna0x0_ink[%w%-]*@") then
			return true, "Wally", string.match(name, "^yuna0x0_ink[%w%-]*@(.+)$")
		elseif name == ".pesde" or string.match(name, "^yuna0x0%+ink[%w_]*$") then
			return true,
				"pesde",
				if previous and string.match(previous.Name, "^%d+%.%d+%.%d+")
					then previous.Name
					else nil
		elseif
			name == "node_modules"
			or name == "rbxts_include"
			or name == "@rbxts"
			or name == "@yuna0x0"
		then
			local typescript = name == "rbxts_include"
				or item:FindFirstAncestor("rbxts_include") ~= nil
			return true, if typescript then "npm / roblox-ts" else "npm", nil
		elseif
			name == "Packages"
			or (item ~= root and item:IsA("ModuleScript"))
			or (item ~= root and item:GetAttribute("InkCustom") == true and not (bundled and item == root.Parent))
			or name == "ServerPackages"
			or name == "roblox_packages"
			or item:GetAttribute("InkManaged") == false
			or item:GetAttribute("InkExternal") == true
		then
			external = true
		end
		previous = item
		item = item.Parent
	end
	for _, child in root:GetDescendants() do
		if child:IsA("PackageLink") then
			return true, "Roblox", nil
		elseif
			child:GetAttribute("InkManaged") == false
			or child:GetAttribute("InkExternal") == true
			or (
				root:GetAttribute("InkLibrary") == "InkDebugger"
				and child:GetAttribute("InkCustom") == true
			)
		then
			external = true
		end
	end
	return external, nil, nil
end

local function library(root: Instance): string?
	local kind = root:GetAttribute("InkLibrary")
	if type(kind) == "string" and templates[kind] then
		return kind
	end
	if
		root:IsA("Folder")
		and root:FindFirstChild("DialogueView")
		and root:FindFirstChild("Server")
		and root:FindFirstChild("ink")
	then
		return "InkRoblox"
	elseif
		root:IsA("ModuleScript")
		and root:FindFirstChild("Story")
		and root:FindFirstChild("compiler")
	then
		return "ink"
	end
	return nil
end

local function inspect(root: Instance, kind: string): Entry
	local parent = root.Parent
	local bundled = kind == "ink" and parent ~= nil and library(parent) == "InkRoblox"
	local external, manager, packageVersion = provider(root, bundled)
	local declared = root:GetAttribute("InkVersion")
	local managed = root:GetAttribute("InkManaged") == true
	local version = packageVersion
		or (
			if external and type(declared) == "string"
				then declared
				else identify(root, kind, external)
		)
	local state = if external then "external" elseif managed then "managed" else "unmanaged"
	if not external then
		local valid = version ~= nil
		for _, part in { root, if kind == "InkRoblox" then root:FindFirstChild("ink") else nil } do
			local label = part:GetAttribute("InkVersion")
			local owner = part:GetAttribute("InkManaged")
			local marker = part:GetAttribute("InkLibrary")
			local expected = if part == root then kind else "ink"
			if
				(label ~= nil and label ~= version)
				or (marker ~= nil and marker ~= expected)
				or (managed and (owner ~= true or not label or not marker))
				or (owner == true and not managed)
			then
				valid = false
			end
		end
		if not valid then
			state = if managed or declared ~= nil then "modified" else "unknown"
		end
	end
	local runtime = if kind == "InkRoblox" then root:FindFirstChild("ink") else nil
	local custom = root:GetAttribute("InkCustom") == true
		or (bundled and parent ~= nil and parent:GetAttribute("InkCustom") == true)
		or (runtime ~= nil and runtime:GetAttribute("InkCustom") == true)
	local release: string? = if type(declared) == "string" and not packageVersion
		then declared
		else version
	local health: Health.Report?
	local repairable = false
	if not external and (custom or state == "modified" or state == "unknown") then
		if release and release ~= latest then
			if predecessor(kind, release) then
				state = if custom then "custom" else "modified"
			else
				state = "incompatible"
			end
		else
			local ok, result = pcall(function()
				local target = Libraries.create(kind)
				local report = Health.check(root, target)
				target:Destroy()
				return report
			end)
			if ok then
				health = result
				if result.conflict then
					state = "incompatible"
				elseif result.missing then
					state = "incomplete"
				elseif custom then
					state = "custom"
				end
				repairable = managed
					and not bundled
					and result.repairable
					and release == latest
					and root:GetAttribute("InkLibrary") == kind
					and (
						not runtime
						or not runtime:GetAttribute("InkVersion")
						or runtime:GetAttribute("InkVersion") == latest
					)
			end
		end
	end
	return {
		kind = kind,
		root = root,
		path = root:GetFullName(),
		version = release,
		health = health,
		custom = custom,
		repairable = repairable,
		state = state,
		manager = manager,
		bundled = bundled,
	}
end

-- Search only place-owned script locations. Ignore upload models and the
-- plugin itself, even if they are under ServerStorage in a local Studio test.
local services = {
	ReplicatedStorage = true,
	ReplicatedFirst = true,
	ServerStorage = true,
	ServerScriptService = true,
	StarterPlayer = true,
	StarterPack = true,
	StarterGui = true,
	Workspace = true,
} :: { [string]: boolean }

local function visible(root: Instance): boolean
	local item: Instance? = root
	while item and item ~= game do
		if
			item == script.Parent
			or item:GetAttribute("InkBackup") == true
			or item:GetAttribute("InkLibrary") == "InkStudio"
			or (
				item:IsA("Folder")
				and item:FindFirstChild("Main")
				and item:FindFirstChild("Studio")
				and item:FindFirstChild("Storage")
			)
		then
			return false
		end
		if item.Parent == game then
			return services[item.ClassName] == true
		end
		item = item.Parent
	end
	return false
end

local function searchPlace(visit: (Instance) -> boolean): boolean
	for _, service in game:GetChildren() do
		if not services[service.ClassName] then
			continue
		end
		for _, root in service:GetDescendants() do
			if visit(root) then
				return true
			end
		end
	end
	return false
end

-- The services that searchPlace reads, for code that follows changes to them.
function Libraries.contentRoots(): { Instance }
	local roots = {}
	for _, service in game:GetChildren() do
		if services[service.ClassName] then
			table.insert(roots, service)
		end
	end
	return roots
end

-- A saved project or starter remnant that counts for this place. Reads classes,
-- attributes and ancestors only.
function Libraries.isProjectOrStarter(item: Instance): boolean
	return (item:IsA("Folder") or item:IsA("BaseScript") or item:IsA("Model"))
		and (item:GetAttribute("InkProject") == true or item:GetAttribute("InkStarter") == true)
		and visible(item)
end

local marked = "[$InkProject = true], [$InkStarter = true]"

-- Return one saved project or starter remnant without inspecting library source.
-- The engine query narrows the candidates. Every result passes the same check.
function Libraries.findProjectOrStarter(): Instance?
	for _, service in Libraries.contentRoots() do
		local ok, candidates = pcall(function(): { Instance }
			return (service :: any):QueryDescendants(marked)
		end)
		for _, item in if ok then candidates else service:GetDescendants() do
			if Libraries.isProjectOrStarter(item) then
				return item
			end
		end
	end
	return nil
end

-- Check for saved projects and starter remnants without inspecting library source.
function Libraries.hasProjectOrStarter(): boolean
	return Libraries.findProjectOrStarter() ~= nil
end

-- Discover the concrete modules behind package aliases, including renamed roots.
function Libraries.scan(): { Entry }
	local entries: { Entry } = {}
	searchPlace(function(root)
		if root:IsA("Folder") or root:IsA("ModuleScript") then
			local kind = library(root)
			if kind and visible(root) then
				table.insert(entries, inspect(root, kind))
			end
		end
		return false
	end)
	table.sort(entries, function(a: Entry, b: Entry)
		return a.path < b.path
	end)
	return entries
end

-- Flag a missing module only when the shared library is used by an enabled script.
function Libraries.needsInteraction(entry: Entry): boolean
	local root = entry.root
	if
		entry.kind ~= "InkRoblox"
		or root.Parent ~= ReplicatedStorage
		or root.Name ~= "InkRoblox"
		or root:FindFirstChild("Interaction")
	then
		return false
	end
	local template = script.Parent.Starter.Server.Source
	local guard = string.match(template, "\n(if\n.-\nend\n)")
	for _, item in game:GetService("ServerScriptService"):GetDescendants() do
		if
			not item:IsA("Script")
			or not item.Enabled
			or item.RunContext == Enum.RunContext.Client
			or item.RunContext == Enum.RunContext.Plugin
		then
			continue
		end
		local ok, source = pcall(function()
			return ScriptEditor:GetEditorSource(item)
		end)
		if ok and Dependencies.usesInteraction(source, guard) then
			return true
		end
	end
	return false
end

local function commit(apply: () -> ()): (boolean, string?)
	return PlaceHistory.record("InkLibraries", Language.text("manageLibraries"), apply)
end

-- Install only into an empty destination. A bundled runtime is a separate scope.
function Libraries.install(kind: string, debuggerLink: ObjectValue?): (boolean, string?)
	if debuggerLink and (kind ~= "InkDebugger" or debuggerLink.Value ~= nil) then
		return false, "libraryConflict"
	end
	local destination = Libraries.destination(kind)
	if not RunService:IsEdit() or not templates[kind] or destination:FindFirstChild(kind) then
		return false, "libraryConflict"
	end
	for _, entry in Libraries.scan() do
		if entry.kind == kind and not entry.bundled then
			return false, "libraryConflict"
		end
	end
	return commit(function()
		local copy = Libraries.create(kind)
		copy.Parent = destination
		if debuggerLink then
			debuggerLink.Value = copy
		end
	end)
end

local function unique(root: Instance): boolean
	local node: Instance? = root
	while node and node ~= game do
		local parent: Instance? = node.Parent
		if not parent then
			return false
		end
		for _, sibling in parent:GetChildren() do
			if sibling ~= node and sibling.Name == node.Name then
				return false
			end
		end
		node = parent
	end
	return node == game
end

-- Ownership permits removal only at an unambiguous, original installation path.
function Libraries.ownsLocation(entry: Entry): boolean
	local root = entry.root
	return entry.state == "managed"
		and not entry.custom
		and not entry.bundled
		and entry.version ~= nil
		and root.Name == entry.kind
		and root.Parent == Libraries.destination(entry.kind)
		and unique(root)
end

-- A scan is a snapshot. Check the exact release again before removing it.
function Libraries.verified(entry: Entry): boolean
	local root = entry.root
	if not visible(root) or root:GetFullName() ~= entry.path or library(root) ~= entry.kind then
		return false
	end
	local current = inspect(root, entry.kind)
	return Libraries.ownsLocation(current) and current.version == entry.version
end

-- Panel settings belong to the debugger, independent of any starter or NPC.
function Libraries.debugMode(root: Instance): string?
	local mode = root:GetAttribute("InkDebug")
	local policy = root:FindFirstChild("Policy")
	local panel = root:FindFirstChild("Panel")
	if
		root:IsA("ModuleScript")
		and root:IsDescendantOf(ServerScripts)
		and root:GetAttribute("InkLibrary") == "InkDebugger"
		and root:GetAttribute("InkVersion") == latest
		and root:GetAttribute("InkManaged") == true
		and not root:GetAttribute("InkCustom")
		and not provider(root)
		and unique(root)
		and policy
		and policy:IsA("ModuleScript")
		and unique(policy)
		and panel
		and panel:IsA("LocalScript")
		and not panel.Enabled
		and unique(panel)
		and (mode == "Off" or mode == "View" or mode == "Edit")
	then
		return mode
	end
	return nil
end

-- Recheck the copy and mode when the user confirms. Never edit a script's source here.
function Libraries.setDebugMode(root: Instance, expected: string, mode: string): (boolean, string?)
	if
		not RunService:IsEdit()
		or (mode ~= "Off" and mode ~= "View" and mode ~= "Edit")
		or Libraries.debugMode(root) ~= expected
		or inspect(root, "InkDebugger").state ~= "managed"
	then
		return false, "libraryConflict"
	end
	if expected == mode then
		return true, nil
	end
	return commit(function()
		root:SetAttribute("InkDebug", mode)
	end)
end

-- Only verified predecessor builds are eligible. Manual copies require adoption.
function Libraries.canUpdate(entry: Entry): boolean
	return not entry.bundled
		and predecessor(entry.kind, entry.version)
		and (entry.state == "managed" or entry.state == "unmanaged")
		and not entry.custom
		and unique(entry.root)
end

-- Check references before making any changes, including a restore backup.
type Links = { [ObjectValue]: Instance }
local function references(report: Health.Report): Links?
	local links: Links = {}
	if next(report.scripts) then
		for _, item in game:QueryDescendants("ObjectValue") do
			if item:IsA("ObjectValue") then
				local value = item.Value
				if value and report.scripts[value] then
					if provider(item) then
						return nil
					end
					links[item] = value
				end
			end
		end
	end
	return links
end

-- Keep explicit place links pointing at the same library paths across Undo and Redo.
local function apply(root: Instance, target: Instance, links: Links): Instance
	local updated, replacements = Health.apply(root, target)
	for link, original in links do
		link.Value = assert(replacements[original])
	end
	return updated
end

-- Refresh the inspection after confirmation. Leave unverified copies untouched.
function Libraries.update(entry: Entry, adopt: boolean?): (boolean, string?)
	local root = entry.root
	if
		not RunService:IsEdit()
		or not visible(root)
		or library(root) ~= entry.kind
		or not Libraries.canUpdate(entry)
	then
		return false, "libraryConflict"
	end
	local current = inspect(root, entry.kind)
	if
		not Libraries.canUpdate(current)
		or current.path ~= entry.path
		or current.version ~= entry.version
		or current.state ~= entry.state
		or (current.state == "unmanaged" and not adopt)
	then
		return false, "libraryConflict"
	end
	local target = templates[entry.kind]
	local ok, report = pcall(Health.check, root, target)
	if not ok or not (report.repairable or report.same) then
		return false, "libraryConflict"
	end
	local links = references(report)
	if not links then
		return false, "libraryConflict"
	end
	return commit(function()
		-- A release with the same tree as the bundled build keeps its modules.
		local updated = if report.same then root else apply(root, target, links)
		assert(matches(updated, target, false), "Incomplete update")
		stamp(updated, entry.kind)
		if entry.kind == "InkDebugger" then
			localize(updated)
		end
	end)
end

-- Restore only a plugin-owned release after a second, unchanged inspection.
function Libraries.repair(entry: Entry): (boolean, string?)
	local root = entry.root
	if
		not RunService:IsEdit()
		or not entry.repairable
		or not entry.health
		or not visible(root)
		or not unique(root)
		or library(root) ~= entry.kind
	then
		return false, "libraryConflict"
	end
	local current = inspect(root, entry.kind)
	local version = current.version
	if
		not current.repairable
		or version ~= latest
		or current.version ~= entry.version
		or current.state ~= entry.state
		or current.custom ~= entry.custom
		or current.path ~= entry.path
		or current.bundled
		or not current.health
		or current.health.key ~= entry.health.key
	then
		return false, "libraryConflict"
	end
	local links = references(current.health)
	if not links then
		return false, "libraryConflict"
	end
	return commit(function()
		local target = Libraries.create(entry.kind)
		Health.backup(root)
		local updated = apply(root, target, links)
		target:Destroy()
		updated:SetAttribute("InkCustom", nil)
		if entry.kind == "InkDebugger" then
			localize(updated)
		end
		if entry.kind == "InkRoblox" then
			local runtime = updated:FindFirstChild("ink")
			if runtime then
				runtime:SetAttribute("InkCustom", nil)
			end
		end
	end)
end

return Libraries
