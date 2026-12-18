--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Open the built place in memory, as the plugin does, and play the saved edit.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local ink = require("../../modules/ink/src")
local Dependencies = require("../../plugin/core/Dependencies")
local Language = require("../../plugin/core/Language")
local Preview = require("../../plugin/core/Preview")
local Project = require("../../plugin/core/Project")

local place = roblox.deserializePlace(fs.readFile(process.args[1] or "example.rbxl"))
assert(
	Dependencies.usesInteraction(place:GetService("ServerScriptService").Server.Source),
	"The library check must recognize the server import"
)
local server = place:GetService("ServerStorage")
local library = place:GetService("ReplicatedStorage").InkRoblox
assert(library.Interaction:IsA("ModuleScript"), "Missing NPC prompt bindings")

-- Lune provides the instance tree, but no Studio undo or selection.
local services = {
	ServerStorage = server,
	ChangeHistoryService = {
		TryBeginRecording = function()
			return "save"
		end,
		FinishRecording = function(_, _, operation)
			assert(operation == roblox.Enum.FinishRecordingOperation.Commit, "Editor save failed")
		end,
	},
	Selection = { Set = function() end },
}
local game = {
	GetService = function(_, name)
		return services[name]
	end,
}
local Stories =
	luau.load(fs.readFile("modules/roblox/src/Stories.luau"), { environment = { game = game } })()
local PlaceHistory = luau.load(fs.readFile("plugin/PlaceHistory.luau"), {
	environment = { game = game, Enum = roblox.Enum },
})()
local Storage = luau.load(fs.readFile("plugin/Storage.luau"), {
	environment = {
		script = {
			Parent = {
				InkRoblox = { Stories = Stories },
				PlaceHistory = PlaceHistory,
				core = { Language = Language, Project = Project },
			},
		},
		require = function(module)
			return assert(module, "Unknown Storage dependency")
		end,
		game = game,
		Instance = roblox.Instance,
		Enum = roblox.Enum,
		Content = roblox.Content,
	},
})()

local projects = Storage.projects()
assert(#projects == 1 and projects[1] == server.InkStories.Ferry, "Expected the Ferry project")
local folder = projects[1]
assert(
	folder:GetAttribute("InkFerry") == true and folder:GetAttribute("InkProjectVersion") == 1,
	"Wrong project metadata"
)
local saved = Storage.open(folder)
local main = saved.main
assert(
	main == "ferry.ink" and saved.files[main] == fs.readFile("example/ferry.ink"),
	"Wrong source"
)
assert(folder.Sources[main]:IsA("StringValue"), "Expected plain ink source")
local info = Stories.inspect(folder)
assert(
	info.name == "Ferry" and info.main == main and not info.compileFailed,
	"Wrong project metadata"
)
info.files[1] = "changed.ink"
assert(Stories.inspect(folder).files[1] == main, "Metadata leaked into the saved project")
local located, file = Stories.locate(folder.Sources[main])
assert(
	located == folder and file == main and not Stories.locate(server),
	"Selection resolved to the wrong project"
)
assert(Stories.tryRead(folder) == saved.json, "Current build differs from saved data")

local other = folder:Clone()
other.Name, other.Parent = "Another", server.InkStories
assert(Stories.list()[1] == other, "Project list is not sorted")
other:SetAttribute("InkProject", nil)
assert(
	not Stories.inspect(other) and not Stories.locate(other) and #Stories.list() == 1,
	"Unmarked folder treated as a project"
)
other:SetAttribute("InkProject", true)
local function fails(reason)
	local json, problem = Stories.tryRead(other)
	assert(not json and problem == reason, "Expected " .. reason)
end
other:SetAttribute("InkProjectVersion", 2)
assert(not Stories.inspect(other), "Future metadata accepted")
fails("unsupportedVersion")
other:SetAttribute("InkProjectVersion", nil)
other:SetAttribute("InkCompileFailed", true)
assert(
	Stories.inspect(other).compileFailed and Stories.read(other) == saved.json,
	"Failed edit lost the last build"
)
fails("compileFailed")
other:SetAttribute("InkCompileFailed", nil)
other.Sources[main]:Clone().Parent = other.Sources
assert(not Stories.inspect(other), "Duplicate file accepted")
other.Compiled.Value = "a"
local part = roblox.Instance.new("StringValue")
part.Name, part.Value, part.Parent = "3", "c", other.Compiled
fails("incomplete")
local second = part:Clone()
second.Name, second.Value, second.Parent = "2", "b", other.Compiled
assert(Stories.tryRead(other) == "abc", "Story chunks read out of order")
second:Clone().Parent = other.Compiled
fails("incomplete")
other.Compiled:Destroy()
fails("missing")
assert(not pcall(Stories.read, other), "Missing build accepted")
other:Destroy()
local root = assert(Stories.root())
assert(root:GetAttribute("InkStoriesRoot") == true, "Missing project root attribute")
root:SetAttribute("InkStoriesRoot", nil)
assert(Stories.root() == root, "Legacy place lost its default folder")
root:SetAttribute("InkStoriesRoot", true)
root.Name = "物語 <&>"
assert(Stories.root() == root and Storage.locate(folder) == folder, "Custom root not found")
assert(
	Stories.inspect(folder) and Storage.unchanged(saved),
	"Renaming the root changed the revision"
)
for _, class in { "Folder", "StringValue" } do
	local conflict = roblox.Instance.new(class)
	conflict.Name, conflict.Parent = "InkStories", server
	local found, why = Stories.root()
	assert(not found and why == "conflict" and #Storage.projects() == 0, "Ambiguous root accepted")
	assert(
		not Storage.unchanged(saved) and not Storage.locate(folder),
		"Project opened in an ambiguous root"
	)
	assert(Storage.validateName("New"))
	assert(
		not pcall(Storage.save, saved.files, main, saved.json, saved, "Ferry"),
		"Saved despite a conflict"
	)
	conflict.Name = "Other"
	conflict:SetAttribute("InkStoriesRoot", true)
	assert(not Stories.root() and not pcall(Storage.ensureRoot), "Created a third project root")
	conflict:Destroy()
end
local problem, target = Storage.saveTarget(folder.Name)
assert(not problem and target and target.folder == folder, "Expected a writable project")
local result = Project.compile(ink, saved.files, main)
assert(result.json == Stories.read(folder), "Run lune run tools/lune/compile example/ferry.ink")

for index, speaker in { "Captain", "Clerk" } do
	local session = Preview.start(ink.Story.new(saved.json))
	while session.busy do
		Preview.tick(session)
	end
	assert(session.story.currentChoices[index].text == speaker, "Missing preview speaker")
	Preview.choose(session, index)
	while session.busy do
		Preview.tick(session)
	end
	assert(
		not session.failure and #session.story.currentChoices > 0,
		"Preview ended before the first choice"
	)
	assert(table.find(session.lines[2].tags, "speaker: " .. speaker), "Wrong speaker")
end

local files = table.clone(saved.files)
files[main] = string.gsub(files[main], "Ahoy!", "Hello!")
local edit = Storage.saveFile(ink, saved, files, { [main] = main }, main)
Storage.save(files, main, edit.json, edit, "Renamed Ferry", nil)
assert(folder.Parent == root and not server:FindFirstChild("InkStories"), "Saved to the wrong root")
assert(
	folder.Name == "Renamed Ferry" and folder:GetAttribute("InkFerry") == true,
	"Rename lost the game binding"
)
assert(Storage.open(folder).files[main] == files[main], "Saved source does not match")
local story = ink.Story.new(Stories.read(folder))
story.allowExternalFunctionFallbacks = true
story:ChoosePathString("captain")
assert(string.find(story:Continue(), "Hello!", 1, true), "Game still uses the old compiled story")
print("The Last Ferry opened, previewed both speakers and played the saved edit after a rename.")
