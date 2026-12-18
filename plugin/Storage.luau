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

local Stories = require(script.Parent.InkRoblox.Stories)

local Storage = {}
local PROJECT_VERSION = 1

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

local requested = false

-- Fetch once when the editor opens, without delaying project reads or saves.
function Storage.preloadIcon()
	if requested then
		return
	end
	requested = true
	task.defer(function()
		local image = Instance.new("ImageLabel")
		image.Image = ICON
		local provider = game:GetService("ContentProvider")
		pcall(provider.PreloadAsync, provider, { image })
		image:Destroy()
	end)
end

-- Only a Folder or a Model can have an icon of its own (Studio 0.751).
local function mark(folder: Folder)
	pcall(function()
		if folder.ExplorerIconContent == Content.none then
			folder.ExplorerIconContent = Content.fromUri(ICON)
		end
	end)
end

-- Studio tells a plugin about a double-click only for scripts. So an ink file is
-- a ModuleScript that holds no code, and its text is in the child `Text`.
local STUB = "-- An ink file. Its text is in the child `Text`.\n"
	.. "-- With the ink plugin, a double-click opens the ink editor.\n"
	.. "return nil\n"

local foldersOnly = false

-- An explicit opt-out never attempts a script write, including on later saves.
function Storage.useFolders()
	foldersOnly = true
end

-- A name already backed by a module needs no additional script permission.
function Storage.needsScript(previous: Revision?, names: Project.Files): boolean
	if foldersOnly then
		return false
	end
	local sources = previous and previous.folder:FindFirstChild("Sources")
	for name in names do
		local file = sources and sources:FindFirstChild(name)
		if not file or not file:IsA("ModuleScript") then
			return true
		end
	end
	return false
end

function Storage.hasFolders(folder: Folder): boolean
	local sources = folder:FindFirstChild("Sources")
	return sources ~= nil and sources:FindFirstChildOfClass("Folder") ~= nil
end

local function putFile(parent: Instance, name: string, text: string, allowScript: boolean): boolean
	local previous = parent:FindFirstChild(name)
	if previous and previous:IsA("ModuleScript") then
		put(previous, "Text", text)
		return allowScript
	end
	local file: Instance
	if allowScript then
		local module = Instance.new("ModuleScript")
		module.Name = name
		local ok = pcall(function()
			module.Source = STUB
			module.Parent = parent
		end)
		if ok then
			put(module, "Text", text)
			if previous then
				previous.Parent = nil
			end
			return allowScript
		end
		module:Destroy()
	end
	-- After a denial, save the rest of this batch without asking again.
	file = if previous and previous:IsA("Folder") then previous else Instance.new("Folder")
	file.Name = name
	file.Parent = parent
	put(file, "Text", text)
	-- Projects saved before had a StringValue here.
	if previous and previous ~= file then
		previous.Parent = nil
	end
	return false
end

local function readFile(file: Instance): string
	return read(if file:IsA("StringValue") then file else file:FindFirstChild("Text"))
end

local function snapshot(folder: Folder): Revision
	local version = folder:GetAttribute("InkProjectVersion")
	if version ~= nil and version ~= PROJECT_VERSION then
		error(Language.text("newerProject"), 0)
	end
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

local function valid(folder: Instance): boolean
	return Stories.locate(folder) == folder
end

-- Call only inside the recording that creates the first project.
function Storage.ensureRoot(): Folder
	local root, conflict = Stories.root()
	if conflict then
		error(Language.text("rootFolder"), 0)
	end
	if root then
		return root
	end
	local folder = Instance.new("Folder")
	folder.Name = "InkStories"
	folder:SetAttribute("InkStoriesRoot", true)
	folder.Parent = ServerStorage
	return folder
end

Storage.root = Stories.root
Storage.projects = Stories.list
Storage.locate = Stories.locate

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
	local root, conflict = Stories.root()
	if conflict then
		return false
	end
	local selected = Selection:Get()
	for _, value in selected do
		if not value:IsA("StringValue") or (root and value:IsDescendantOf(root)) then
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
	local folder = previous.folder
	if not valid(folder) or previous.name ~= folder.Name then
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
	local root, conflict = Stories.root()
	if conflict then
		return Language.text("rootFolder"), nil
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
			putFile(sources, filename, savedFiles[filename], not foldersOnly)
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

-- Prepare a new project before the place setup commits its single undo step.
function Storage.prepare(name: string, files: Project.Files, main: string, json: string): Folder
	assert(files[main], Language.text("missingMain"))
	local folder = Instance.new("Folder")
	folder.Name = name
	folder:SetAttribute("InkProject", true)
	folder:SetAttribute("InkProjectVersion", PROJECT_VERSION)
	folder:SetAttribute("InkMain", main)
	local sources = Instance.new("Folder")
	sources.Name = "Sources"
	sources.Parent = folder
	local allowScript = not foldersOnly
	for filename, text in files do
		Project.checkName(filename)
		allowScript = putFile(sources, filename, text, allowScript)
	end
	put(folder, "Compiled", json)
	mark(folder)
	return folder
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
		local root = Storage.ensureRoot()
		folder.Name = destination
		folder.Parent = root
		local sources = folder:FindFirstChild("Sources") or Instance.new("Folder")
		sources.Name = "Sources"
		sources.Parent = folder
		local allowScript = not foldersOnly
		for filename, text in files do
			allowScript = putFile(sources, filename, text, allowScript)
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
		folder:SetAttribute("InkProjectVersion", PROJECT_VERSION)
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
