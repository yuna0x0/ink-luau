--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local ChangeHistory = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local ServerStorage = game:GetService("ServerStorage")
local StudioService = game:GetService("StudioService")
local Language = require(script.Parent.core.Language)
local Project = require(script.Parent.core.Project)

local Storage = {}
-- The logo in the Explorer, uploaded. This variant reads on both Studio themes.
local ICON = "rbxassetid://109737400525900"
export type Revision = {
	name: string,
	folder: Folder,
	files: Project.Files,
	main: string,
	json: string?,
	failed: boolean,
}

local function put(parent: Instance, name: string, text: string)
	local value = parent:FindFirstChild(name) or Instance.new("StringValue")
	assert(value:IsA("StringValue"), "Expected ink data")
	value.Name = name
	local chunks = Project.chunks(text)
	value.Value = chunks[1]
	for i = 2, math.max(#value:GetChildren() + 1, #chunks) do
		local key = tostring(i)
		local part = value:FindFirstChild(key)
		if chunks[i] then
			local child = part or Instance.new("StringValue")
			assert(child:IsA("StringValue"), "Expected ink data")
			child.Name = key
			child.Value = chunks[i]
			child.Parent = value
		elseif part then
			part.Parent = nil
		end
	end
	value.Parent = parent
end

local function read(value: Instance?): string
	assert(value and value:IsA("StringValue"), "Missing ink data")
	local parts = { value.Value }
	for i = 2, #value:GetChildren() + 1 do
		local part = value:FindFirstChild(tostring(i))
		assert(part and part:IsA("StringValue") and #part:GetChildren() == 0, "Invalid ink data")
		parts[i] = part.Value
	end
	return table.concat(parts)
end

-- Only a Folder or a Model can have an icon of its own (Studio 0.751).
local function mark(folder: Folder)
	pcall(function()
		folder.ExplorerIconContent = Content.fromUri(ICON)
	end)
end

-- Studio tells a plugin about a double-click only for scripts. So an ink file is
-- a ModuleScript that holds no code, and its text is in the child `Text`.
local STUB = "-- An ink file. Its text is in the child `Text`.\n"
	.. "-- With the ink plugin, a double-click opens the ink editor.\n"
	.. "return nil\n"

local function putFile(parent: Instance, name: string, text: string)
	local previous = parent:FindFirstChild(name)
	if previous and previous:IsA("ModuleScript") then
		put(previous, "Text", text)
		return
	end
	local file: Instance = Instance.new("ModuleScript")
	file.Name = name
	local allowed = pcall(function()
		(file :: any).Source = STUB
		file.Parent = parent
	end)
	if not allowed then
		-- The user can forbid a plugin to add scripts. The text is kept in a folder
		-- then, which opens from the toolbar.
		file = if previous and previous:IsA("Folder") then previous else Instance.new("Folder")
		file.Name = name
		file.Parent = parent
	end
	put(file, "Text", text)
	-- Projects saved before had a StringValue here.
	if previous and previous ~= file then
		previous.Parent = nil
	end
end

local function readFile(file: Instance): string
	return read(if file:IsA("StringValue") then file else file:FindFirstChild("Text"))
end

local function snapshot(folder: Folder): Revision
	local sources = folder:FindFirstChild("Sources")
	assert(sources and sources:IsA("Folder"), Language.text("missingSources"))
	local files: Project.Files = {}
	for _, source in sources:GetChildren() do
		assert(not files[source.Name], Language.text("duplicate", { name = source.Name }))
		Project.checkName(source.Name)
		files[source.Name] = readFile(source)
	end
	local main = folder:GetAttribute("InkMain")
	assert(type(main) == "string" and files[main], Language.text("missingMain"))
	local compiled = folder:FindFirstChild("Compiled")
	local failed = folder:GetAttribute("InkCompileFailed") == true
	return {
		folder = folder,
		name = folder.Name,
		files = files,
		main = main,
		json = if failed and not compiled then nil else read(compiled),
		failed = failed,
	}
end

-- Only direct children of InkStories that carry the plugin marker are projects.
local function valid(folder: Instance): boolean
	return folder:IsA("Folder")
		and folder:GetAttribute("InkProject") == true
		and folder.Parent ~= nil
		and folder.Parent == ServerStorage:FindFirstChild("InkStories")
end

function Storage.projects(): { Folder }
	local root = ServerStorage:FindFirstChild("InkStories")
	local list: { Folder } = {}
	if root then
		for _, folder in root:GetChildren() do
			if folder:IsA("Folder") and valid(folder) then
				table.insert(list, folder)
			end
		end
	end
	table.sort(list, function(a, b)
		return string.lower(a.Name) < string.lower(b.Name)
	end)
	return list
end

-- Use the object that Studio actually opened, even if selection changed.
function Storage.locate(object: Instance?): (Folder?, string?)
	local child: Instance? = nil
	local grandchild: Instance? = nil
	while object do
		if object:IsA("Folder") and valid(object) then
			return object,
				if child and child.Name == "Sources" and grandchild then grandchild.Name else nil
		end
		grandchild, child, object = child, object, object.Parent
	end
	return nil, nil
end

function Storage.selected(): (Folder?, string?)
	local selection = Selection:Get()
	if #selection == 1 then
		return Storage.locate(selection[1])
	end
	return nil, nil
end

function Storage.isFile(object: Instance): boolean
	local text = object:FindFirstChild("Text")
	if not object:IsA("ModuleScript") or not text or not text:IsA("StringValue") then
		return false
	end
	local folder, file = Storage.locate(object)
	return folder ~= nil
		and file == object.Name
		and object.Parent == folder:FindFirstChild("Sources")
		and string.match(string.lower(object.Name), "%.ink$") ~= nil
end

local opening = { "InkLuauExplorerOpen" }

-- Explorer opens the script before it notifies plugins. Protect only the
-- generated tab, then recheck it after Studio acknowledges the read-only request.
function Storage.closeStub(document: ScriptDocument, file: Instance)
	local requested = false
	local ok, closed = pcall(function()
		if document:GetText() ~= STUB or document:IsReadOnly() then
			return false
		end
		requested = true
		document:AddReadOnlyReasonsAsync(opening)
		local reasons = document:GetReadOnlyReasons()
		if
			#reasons ~= 1
			or reasons[1] ~= opening[1]
			or document:GetScript() ~= file
			or not Storage.isFile(file)
			or document:GetText() ~= STUB
		then
			return false
		end
		return document:CloseAsync()
	end)
	if requested and (not ok or not closed) then
		pcall(function()
			document:RemoveReadOnlyReasonsAsync(opening)
		end)
	end
end

function Storage.open(folder: Folder): Revision
	if not valid(folder) then
		error(Language.text("changed"), 0)
	end
	return snapshot(folder)
end

function Storage.hasSources(): boolean
	local selected = Selection:Get()
	for _, value in selected do
		if not value:IsA("StringValue") or value:FindFirstAncestor("InkStories") then
			return false
		end
	end
	return #selected > 0
end

function Storage.sources(): (Project.Files, string)
	if not Storage.hasSources() then
		error(Language.text("onlySources"), 0)
	end
	local list = {}
	for _, value in Selection:Get() do
		assert(value:IsA("StringValue"))
		local name = if string.match(string.lower(value.Name), "%.ink$")
			then value.Name
			else Project.filename({}, value.Name)
		table.insert(list, { name = name, text = value.Value })
	end
	return Project.fromFiles(list)
end

function Storage.import(): (Project.Files?, string?)
	local selection = StudioService:PromptImportFilesAsync({ "ink" })
	if not selection or #selection == 0 then
		return nil, nil
	end
	local list = {}
	for _, file in selection do
		assert(file:IsA("File"), Language.text("expectedInk"))
		table.insert(list, { name = file.Name, text = file:GetBinaryContents() })
	end
	return Project.fromFiles(list)
end

function Storage.unchanged(previous: Revision): boolean
	local root = ServerStorage:FindFirstChild("InkStories")
	local folder = previous.folder
	if not root or folder.Parent ~= root or not valid(folder) or previous.name ~= folder.Name then
		return false
	end
	local current = snapshot(folder)
	if
		current.main ~= previous.main
		or current.json ~= previous.json
		or current.failed ~= previous.failed
	then
		return false
	end
	return Project.matches(previous.files, current.files)
end

-- A detached save may offer to replace one unambiguous ink project.
-- New Project, Rename and the write itself still reject every collision.
local function destination(name: string, current: Folder?): (string?, Folder?)
	if #name > 100 then
		return Language.text("nameLimit"), nil
	end
	if not Project.validName(name) then
		return Language.text("badProjectName"), nil
	end
	local root: Instance? = nil
	for _, child in ServerStorage:GetChildren() do
		if child.Name == "InkStories" then
			if root or not child:IsA("Folder") then
				return Language.text("rootFolder"), nil
			end
			root = child
		end
	end
	local target: Folder? = nil
	if root then
		for _, item in root:GetChildren() do
			if item.Name == name and item ~= current then
				if current or target or not item:IsA("Folder") or not valid(item) then
					return Language.text("projectExists", { name = name }), nil
				end
				target = item
			end
		end
	end
	return nil, target
end

function Storage.validateName(name: string, current: Folder?): string?
	local problem, target = destination(name, current)
	return if target then Language.text("projectExists", { name = name }) else problem
end

-- A matching name alone does not give the editor ownership of other Studio data.
local function replaceable(folder: Folder): boolean
	local sources = folder:FindFirstChild("Sources")
	if not sources or not sources:IsA("Folder") then
		return false
	end
	local compiled = folder:FindFirstChild("Compiled")
	for _, child in folder:GetChildren() do
		if
			(child.Name == "Sources" and child ~= sources)
			or (child.Name == "Compiled" and child ~= compiled)
		then
			return false
		end
	end
	for _, source in sources:GetChildren() do
		if source:IsA("StringValue") then
			continue
		end
		if
			not (source:IsA("Folder") or source:IsA("ModuleScript"))
			or #source:GetChildren() ~= 1
		then
			return false
		end
		if source:IsA("ModuleScript") and source.Source ~= STUB then
			return false
		end
	end
	return true
end

function Storage.saveTarget(name: string): (string?, Revision?)
	local problem, folder = destination(name, nil)
	if not folder then
		return problem, nil
	end
	local ok, previous = pcall(function(): Revision?
		if replaceable(folder) then
			return Storage.open(folder)
		end
		return nil
	end)
	if not ok or not previous then
		return Language.text("projectExists", { name = name }), nil
	end
	return nil, previous
end

-- Save one source and its derived build in one Studio undo step. Preserve sibling
-- instances, the saved entry point, the folder name and the Explorer selection.
function Storage.saveFile(
	ink: any,
	previous: Revision,
	working: Project.Files,
	names: { [string]: string },
	filename: string
): Revision
	local savedFiles = Project.fileSnapshot(previous.files, working, names, filename)
	if not savedFiles then
		error(Language.text("saveRename"), 0)
	end
	Project.checkName(filename)
	local output = Project.compile(ink, savedFiles, previous.main)
	if not Storage.unchanged(previous) then
		error(Language.text("changed"), 0)
	end
	local folder = previous.folder
	local sources = folder:FindFirstChild("Sources")
	assert(sources and sources:IsA("Folder"), Language.text("missingSources"))
	local recording = ChangeHistory:TryBeginRecording("InkSaveFile", Language.text("saveFile"))
	if not recording then
		error(Language.text("busy"), 0)
	end
	local ok, problem = pcall(function()
		local file = sources:FindFirstChild(filename)
		if file then
			if file:IsA("StringValue") then
				put(sources, filename, savedFiles[filename])
			else
				put(file, "Text", savedFiles[filename])
			end
		else
			putFile(sources, filename, savedFiles[filename])
		end
		if output.json then
			put(folder, "Compiled", output.json)
		end
		folder:SetAttribute("InkCompileFailed", if output.json then nil else true)
	end)
	ChangeHistory:FinishRecording(
		recording,
		if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
	)
	if not ok then
		error(tostring(problem), 0)
	end
	return {
		folder = folder,
		name = previous.name,
		files = savedFiles,
		main = previous.main,
		json = output.json or previous.json,
		failed = output.json == nil,
	}
end

function Storage.save(
	files: Project.Files,
	main: string,
	json: string?,
	previous: Revision?,
	name: string?,
	replacement: Revision?
): Revision
	assert(files[main], Language.text("missingMain"))
	for filename in files do
		Project.checkName(filename)
	end
	local root = ServerStorage:FindFirstChild("InkStories") or Instance.new("Folder")
	if not root:IsA("Folder") then
		error(Language.text("rootFolder"), 0)
	end
	if replacement then
		if previous or replacement.name ~= name or not replaceable(replacement.folder) then
			error(Language.text("changed"), 0)
		end
		previous = replacement
	end
	if previous and not Storage.unchanged(previous) then
		error(Language.text("changed"), 0)
	end
	local folder = if previous then previous.folder else Instance.new("Folder")
	local destination = name or (if previous then previous.name else nil)
	assert(destination, Language.text("projectName"))
	local collision = Storage.validateName(destination, folder)
	if collision then
		error(collision, 0)
	end
	if not previous then
		folder:SetAttribute("InkProject", true)
	end
	-- Keep instance references intact and group all changes in one undo step.
	local recording = ChangeHistory:TryBeginRecording("InkSave", Language.text("undoSave"))
	if not recording then
		error(Language.text("busy"), 0)
	end
	local ok, problem = pcall(function()
		-- In the place first: Studio checks there whether the plugin may add scripts.
		if not root.Parent then
			root.Name = "InkStories"
			root.Parent = ServerStorage
		end
		folder.Name = destination
		folder.Parent = root
		local sources = folder:FindFirstChild("Sources") or Instance.new("Folder")
		sources.Name = "Sources"
		sources.Parent = folder
		for filename, text in files do
			putFile(sources, filename, text)
		end
		for _, source in sources:GetChildren() do
			if not files[source.Name] then
				source.Parent = nil
			end
		end
		-- Source is editable even when ink cannot yet build a playable story.
		if json then
			put(folder, "Compiled", json)
		end
		folder:SetAttribute("InkCompileFailed", if json then nil else true)
		folder:SetAttribute("InkMain", main)
		mark(folder)
	end)
	ChangeHistory:FinishRecording(
		recording,
		if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel
	)
	if not ok then
		error(tostring(problem), 0)
	end
	Selection:Set({ folder })
	return {
		folder = folder,
		name = folder.Name,
		files = table.clone(files),
		main = main,
		json = json or (if previous then previous.json else nil),
		failed = json == nil,
	}
end

return Storage
