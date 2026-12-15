--!strict

local ChangeHistory = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local ServerStorage = game:GetService("ServerStorage")
local StudioService = game:GetService("StudioService")
local Project = require(script.Parent.core.Project)

local Storage = {}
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

local function snapshot(folder: Folder): Revision
	local sources = folder:FindFirstChild("Sources")
	assert(sources and sources:IsA("Folder"), "Missing ink sources")
	local files: Project.Files = {}
	for _, source in sources:GetChildren() do
		assert(not files[source.Name], "Duplicate source file")
		files[source.Name] = read(source)
	end
	local main = folder:GetAttribute("InkMain")
	assert(type(main) == "string" and files[main], "Missing main file")
	return {
		folder = folder,
		files = files,
		main = main,
		json = read(folder:FindFirstChild("Compiled")),
	}
end

function Storage.open(): (Project.Files, string, Revision?)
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
				error("Select only ink source StringValues.", 0)
			end
			local name = value.Name
			if not string.match(string.lower(name), "%.ink$") then
				name ..= ".ink"
			end
			table.insert(list, { name = name, text = value.Value })
		end
		local files, main = Project.fromFiles(list)
		return files, main, nil
	end
	while selected and not selected:GetAttribute("InkProject") do
		selected = selected.Parent
	end
	if
		not selected
		or not selected:IsA("Folder")
		or selected.Parent ~= ServerStorage:FindFirstChild("InkStories")
	then
		error("Select an ink project or a source StringValue in Explorer.", 0)
	end
	local project = snapshot(selected)
	return table.clone(project.files), project.main, project
end

function Storage.import(): (Project.Files?, string?)
	local selection = StudioService:PromptImportFilesAsync({ "ink" })
	if not selection or #selection == 0 then
		return nil, nil
	end
	local list = {}
	for _, file in selection do
		assert(file:IsA("File"), "Expected an ink file")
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
		error("ServerStorage.InkStories must be a folder", 0)
	end
	if previous and not unchanged(previous, root) then
		error("The project changed in Studio. Reopen it before saving.", 0)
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
	local recording = ChangeHistory:TryBeginRecording("InkSave", "Save ink story")
	if not recording then
		error("Studio is busy. Try saving again.", 0)
	end
	local ok, problem = pcall(function()
		local sources = folder:FindFirstChild("Sources") or Instance.new("Folder")
		sources.Name = "Sources"
		for filename, text in files do
			put(sources, filename, text)
		end
		sources.Parent = folder
		put(folder, "Compiled", json)
		folder:SetAttribute("InkMain", main)
		folder.Parent = root
		if not root.Parent then
			root.Name = "InkStories"
			root.Parent = ServerStorage
		end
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
