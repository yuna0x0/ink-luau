--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editor = game:GetService("ScriptEditorService")
local RunService = game:GetService("RunService")
local Language = require(script.Parent.core.Language)
local Libraries = require(script.Parent.Libraries)
local PlaceHistory = require(script.Parent.PlaceHistory)
local Checks = require(script.Parent.RemovalChecks)
local Setup = require(script.Parent.PlaceSetup)
local Starter = require(script.Parent.StarterRemoval)
local Changes = {}

type Node = { parent: Instance?, name: string }
export type Connection = { link: ObjectValue, server: Instance, id: string, path: string }
export type Review = {
	entry: Libraries.Entry,
	items: { [Instance]: Node },
	connection: Connection?,
	mode: string?,
	locale: string?,
}

-- Reuse the starter's ownership checks. Only its generated optional slot can change.
function Changes.connection(target: Instance?): Connection?
	local review = Starter.review()
	if not review or not review.id then
		return nil
	end
	local server = review.roots[1]
	local link = server:FindFirstChild("Debugger")
	if
		not link
		or not link:IsA("ObjectValue")
		or link.Value ~= target
		or Setup.managedAncestor(link)
	then
		return nil
	end
	return { link = link, server = server, id = review.id, path = link:GetFullName() }
end

local function sameConnection(a: Connection?, b: Connection?): boolean
	if not a or not b then
		return a == b
	end
	return a.link == b.link and a.server == b.server and a.id == b.id and a.path == b.path
end

-- The install review must say when it will connect the new copy to the starter.
function Changes.install(kind: string, connection: Connection?): (boolean, string?)
	if kind == "InkDebugger" and not sameConnection(connection, Changes.connection(nil)) then
		return false, "libraryConflict"
	end
	return Libraries.install(kind, if connection then connection.link else nil)
end

-- A release fingerprint covers source, license text and tree structure. Also
-- protect user metadata and properties that an update could otherwise preserve.
local defaults: { [string]: Instance } = {
	Folder = script.Parent.InkRoblox,
	ModuleScript = script.Parent.InkRoblox.ink,
	StringValue = script.Parent.InkRoblox.ink.LICENSE,
	LocalScript = script.Parent.InkDebugger.Panel,
}

local function unchanged(entry: Libraries.Entry): boolean
	local root = entry.root
	local tree = root:GetDescendants()
	table.insert(tree, root)
	local debugger = entry.kind == "InkDebugger"
	local locale = root:GetAttribute("InkLocale")
	local lang = if type(locale) == "string" then Language.all[locale] else nil
	if debugger and (not lang or not Libraries.debugMode(root)) then
		return false
	end
	for _, item in tree do
		local original = defaults[item.ClassName]
		if
			not original
			or not item.Archivable
			or #item:GetTags() > 0
			or not Checks.sameProperties(item, original, nil)
		then
			return false
		end
		local attrs = item:GetAttributes()
		if item == root or (entry.kind == "InkRoblox" and item == root:FindFirstChild("ink")) then
			if
				attrs.InkLibrary ~= item.Name
				or attrs.InkVersion ~= entry.version
				or attrs.InkManaged ~= true
			then
				return false
			end
			attrs.InkLibrary, attrs.InkVersion, attrs.InkManaged = nil, nil, nil
			if debugger then
				attrs.InkDebug, attrs.InkLocale = nil, nil
			end
		elseif debugger and item.Name == "Panel" and lang then
			for key in defaults.LocalScript:GetAttributes() do
				if attrs[key] ~= lang[key] then
					return false
				end
				attrs[key] = nil
			end
		end
		if next(attrs) then
			return false
		end
	end
	return true
end

-- Hide removal for all copies outside the verified, standalone install locations.
function Changes.canRemove(entry: Libraries.Entry): boolean
	if not Libraries.ownsLocation(entry) then
		return false
	end
	local ok, clean = pcall(unchanged, entry)
	return ok and clean
end

local function inspect(entry: Libraries.Entry): (Review?, string?, Instance?)
	if not RunService:IsEdit() or not Libraries.verified(entry) or not Changes.canRemove(entry) then
		return nil, "libraryConflict", entry.root
	end
	local root, kind = entry.root, entry.kind
	if kind == "InkRoblox" and Setup.isFerry() then
		return nil, "libraryFerry", nil
	end
	local items: { [Instance]: Node } = {}
	local tree = root:GetDescendants()
	table.insert(tree, root)
	for _, item in tree do
		if
			(item:IsA("ModuleScript") or item:IsA("LocalScript"))
			and Editor:FindScriptDocument(item)
		then
			return nil, "libraryOpen", item
		end
		items[item] = { parent = item.Parent, name = item.Name }
	end
	local connection = if kind == "InkDebugger" then Changes.connection(root) else nil
	local reason = "libraryReferenced"
	local blocker = Checks.inUse(items, function(obj)
		if kind == "InkRoblox" then
			if obj:IsA("BaseScript") and obj:GetAttribute("InkStarter") == true then
				reason = "libraryStarter"
				return true
			elseif obj:IsA("Folder") and obj:GetAttribute("InkFerry") == true then
				reason = "libraryFerry"
				return true
			end
		end
		return false
	end, if connection then connection.link else nil)
	if blocker then
		return nil, reason, blocker
	end
	return {
		entry = entry,
		items = items,
		connection = connection,
		mode = root:GetAttribute("InkDebug") :: string?,
		locale = root:GetAttribute("InkLocale") :: string?,
	},
		nil,
		nil
end

-- Inspect dependencies on demand, once per review and once at confirmation.
function Changes.review(entry: Libraries.Entry): (Review?, string?, Instance?)
	local ok, review, reason, at = pcall(inspect, entry)
	if not ok then
		return nil, "libraryConflict", nil
	end
	return review, reason, at
end

-- A same-name replacement needs a fresh confirmation, even with identical code.
function Changes.remove(review: Review): (boolean, string?)
	local now, reason = Changes.review(review.entry)
	if not now then
		return false, reason
	end
	if
		not sameConnection(now.connection, review.connection)
		or now.mode ~= review.mode
		or now.locale ~= review.locale
	then
		return false, "libraryConflict"
	end
	for item, old in review.items do
		local current = now.items[item]
		if not current or current.parent ~= old.parent or current.name ~= old.name then
			return false, "libraryConflict"
		end
	end
	for item in now.items do
		if not review.items[item] then
			return false, "libraryConflict"
		end
	end
	local connection = now.connection
	return PlaceHistory.record(
		"InkLibraries",
		Language.text("removeLibrary", { name = review.entry.kind }),
		function()
			if connection then
				connection.link.Value = nil
			end
			now.entry.root.Parent = nil
		end
	)
end

return Changes
