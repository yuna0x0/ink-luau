--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Saved projects are data. Never require a module from a project's Sources folder.
local ServerStorage = game:GetService("ServerStorage")
local Stories = {}

-- A detached summary of a saved project.
export type ProjectInfo = {
	-- The project folder name.
	name: string,
	-- The entry file, including its extension.
	main: string,
	-- Saved file names in alphabetical order.
	files: { string },
	-- The last save had errors. An earlier build may still be present.
	compileFailed: boolean,
}

-- Resolves the project folder directly under ServerStorage. New places use InkStories.
-- To rename it, set the boolean attribute InkStoriesRoot to true before renaming.
-- Returns nil if absent, or nil and "conflict" for ambiguous or invalid roots.
function Stories.root(): (Folder?, string?)
	local root: Folder? = nil
	for _, child in ServerStorage:GetChildren() do
		if child.Name == "InkStories" or child:GetAttribute("InkStoriesRoot") == true then
			if root or not child:IsA("Folder") then
				return nil, "conflict"
			end
			root = child
		end
	end
	return root, nil
end

local function project(folder: Instance, root: Folder?): boolean
	return folder:IsA("Folder")
		and folder:GetAttribute("InkProject") == true
		and folder.Parent ~= nil
		and folder.Parent == root
end

local function alphabetical(a: string, b: string): boolean
	local x, y = string.lower(a), string.lower(b)
	return if x == y then a < b else x < y
end

-- Lists the marked project folders by name. Returns an empty list on root conflicts.
function Stories.list(): { Folder }
	local root = Stories.root()
	local list: { Folder } = {}
	if root then
		for _, folder in root:GetChildren() do
			if folder:IsA("Folder") and project(folder, root) then
				table.insert(list, folder)
			end
		end
	end
	table.sort(list, function(a, b)
		return alphabetical(a.Name, b.Name)
	end)
	return list
end

-- Finds the project containing an Explorer selection and, for a source, its file name.
-- Returns nil outside a saved project.
function Stories.locate(object: Instance?): (Folder?, string?)
	local root = Stories.root()
	local child: Instance? = nil
	local file: Instance? = nil
	while object do
		if object:IsA("Folder") and project(object, root) then
			return object, if child and child.Name == "Sources" and file then file.Name else nil
		end
		file, child, object = child, object, object.Parent
	end
	return nil, nil
end

local function unique(parent: Instance, name: string): Instance?
	local found: Instance? = nil
	for _, child in parent:GetChildren() do
		if child.Name == name then
			if found then
				return nil
			end
			found = child
		end
	end
	return found
end

local function supported(folder: Instance): boolean
	local version = folder:GetAttribute("InkProjectVersion")
	return version == nil or version == 1
end

-- Returns saved file names without reading script source. Returns nil for an
-- unknown format, an unmarked project or an incomplete file list.
function Stories.inspect(folder: Instance): ProjectInfo?
	if not project(folder, Stories.root()) or not supported(folder) then
		return nil
	end
	local sources = unique(folder, "Sources")
	local main = folder:GetAttribute("InkMain")
	if not sources or not sources:IsA("Folder") or type(main) ~= "string" then
		return nil
	end
	local files, seen = {}, {}
	for _, file in sources:GetChildren() do
		local text = if file:IsA("StringValue") then file else unique(file, "Text")
		if seen[file.Name] or not text or not text:IsA("StringValue") then
			return nil
		end
		seen[file.Name] = true
		table.insert(files, file.Name)
	end
	if not seen[main] then
		return nil
	end
	table.sort(files, alphabetical)
	return {
		name = folder.Name,
		main = main,
		files = files,
		compileFailed = folder:GetAttribute("InkCompileFailed") == true,
	}
end

local function compiledStory(folder: Instance): (string?, string?)
	local compiled = unique(folder, "Compiled")
	if not compiled or not compiled:IsA("StringValue") or compiled.Value == "" then
		return nil, "missing"
	end
	local parts = { compiled.Value }
	local chunks = compiled:GetChildren()
	for _, part in chunks do
		local index = tonumber(part.Name)
		if
			not index
			or index < 2
			or index > #chunks + 1
			or index % 1 ~= 0
			or tostring(index) ~= part.Name
			or parts[index] ~= nil
			or not part:IsA("StringValue")
			or #part:GetChildren() ~= 0
			or part.Value == ""
		then
			return nil, "incomplete"
		end
		parts[index] = part.Value
	end
	return table.concat(parts), nil
end

-- Reads the last successful build, even after a failed edit. Raises an error if the
-- compiled story is missing or incomplete. Use `tryRead` to require a current build.
function Stories.read(project: Instance): string
	local json, reason = compiledStory(project)
	if not json then
		if reason == "missing" then
			error(
				`{project:GetFullName()} has no compiled ink story. Save it with the ink plugin.`,
				2
			)
		end
		error(`{project:GetFullName()}.Compiled is incomplete.`, 2)
	end
	return json
end

-- Returns the current compiled JSON, or nil and a reason (`compileFailed`,
-- `unsupportedVersion`, `missing` or `incomplete`). Checks storage, not JSON syntax.
function Stories.tryRead(project: Instance): (string?, string?)
	if not supported(project) then
		return nil, "unsupportedVersion"
	end
	if project:GetAttribute("InkCompileFailed") == true then
		return nil, "compileFailed"
	end
	return compiledStory(project)
end

return Stories
