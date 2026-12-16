--!strict

local ChangeHistory = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local ServerStorage = game:GetService("ServerStorage")
local StudioService = game:GetService("StudioService")
local Language = require(script.Parent.core.Language)
local Project = require(script.Parent.core.Project)

local Storage = {}
-- The logo in the Explorer, uploaded. This variant reads on both Studio themes.
local ICON = "rbxassetid://109737400525900"
export type Revision = { folder: Folder, files: Project.Files, main: string, json: string }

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
		files[source.Name] = readFile(source)
	end
	local main = folder:GetAttribute("InkMain")
	assert(type(main) == "string" and files[main], Language.text("missingMain"))
	return {
		folder = folder,
		files = files,
		main = main,
		json = read(folder:FindFirstChild("Compiled")),
	}
end

-- The saved project that contains the selected object, and the ink file if the
-- selection is one.
function Storage.selected(): (Folder?, string?)
	local selected: Instance? = Selection:Get()[1]
	local root = ServerStorage:FindFirstChild("InkStories")
	local file: string? = nil
	while selected and selected.Parent ~= root do
		local parent: Instance? = selected.Parent
		if
			parent
			and parent.Name == "Sources"
			and parent.Parent
			and parent.Parent.Parent == root
		then
			file = selected.Name
		end
		selected = parent
	end
	if root and selected and selected:IsA("Folder") and selected:GetAttribute("InkProject") then
		return selected, file
	end
	return nil, nil
end

-- Whether the object is a saved ink file that Studio opens as a script.
function Storage.isFile(object: Instance): boolean
	local sources = object.Parent
	local project = sources and sources.Parent
	return object:IsA("ModuleScript")
		and sources ~= nil
		and sources.Name == "Sources"
		and project ~= nil
		and project:GetAttribute("InkProject") ~= nil
		and project.Parent ~= nil
		and project.Parent == ServerStorage:FindFirstChild("InkStories")
end

-- Also returns the file to show.
function Storage.open(): (Project.Files, string, Revision?, string?)
	local selection = Selection:Get()
	local selected: Instance? = selection[1]
	if
		selected
		and selected:IsA("StringValue")
		and not selected:FindFirstAncestor("InkStories")
	then
		local list = {}
		for _, value in selection do
			if not value:IsA("StringValue") or value:FindFirstAncestor("InkStories") then
				error(Language.text("onlySources"), 0)
			end
			local name = value.Name
			if not string.match(string.lower(name), "%.ink$") then
				name ..= ".ink"
			end
			table.insert(list, { name = name, text = value.Value })
		end
		local files, main = Project.fromFiles(list)
		return files, main, nil, nil
	end
	local folder, file = Storage.selected()
	if not folder then
		error(Language.text("selectProject"), 0)
	end
	local project = snapshot(folder)
	return table.clone(project.files), project.main, project, file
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

local function unchanged(previous: Revision, root: Instance?): boolean
	local folder = previous.folder
	if not root or folder.Parent ~= root or not folder:GetAttribute("InkProject") then
		return false
	end
	local current = snapshot(folder)
	if current.main ~= previous.main or current.json ~= previous.json then
		return false
	end
	for name, text in previous.files do
		if current.files[name] ~= text then
			return false
		end
		current.files[name] = nil
	end
	return next(current.files) == nil
end

function Storage.save(
	files: Project.Files,
	main: string,
	json: string,
	previous: Revision?
): Revision
	local root = ServerStorage:FindFirstChild("InkStories") or Instance.new("Folder")
	if not root:IsA("Folder") then
		error(Language.text("rootFolder"), 0)
	end
	if previous and not unchanged(previous, root) then
		error(Language.text("changed"), 0)
	end
	local folder = if previous then previous.folder else Instance.new("Folder")
	if not previous then
		local name = string.gsub(main, "%.ink$", "")
		if name == "" then
			name = "Story"
		end
		folder.Name = name
		local index = 2
		while root:FindFirstChild(folder.Name) do
			folder.Name = `{name} {index}`
			index += 1
		end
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
		put(folder, "Compiled", json)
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
	return { folder = folder, files = table.clone(files), main = main, json = json }
end

return Storage
