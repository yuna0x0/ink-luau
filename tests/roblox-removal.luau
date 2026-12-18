--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Run after CheckSetup in the same disposable Edit-mode test place.
local History = game:GetService("ChangeHistoryService")
local kit = script.Parent.Kit
local Libraries = require(kit.Libraries)
local Changes = require(kit.LibraryChanges)
local PlaceHistory = require(kit.PlaceHistory)
local Setup = require(kit.PlaceSetup)
local Removal = require(kit.StarterRemoval)
local Storage = require(kit.Storage)
local ink = require(kit.InkRoblox.ink)

-- Exercise the optional debugger slot without disturbing the story or character.
local function checkLibraries(server: Script, library: Instance, debugger: Instance)
	local function find(root: Instance): Libraries.Entry
		for _, entry in Libraries.scan() do
			if entry.root == root then
				return entry
			end
		end
		error("Library missing from scan")
	end
	local ref = assert(server:FindFirstChild("Debugger")) :: ObjectValue
	local blocked, reason = Changes.review(find(library))
	assert(not blocked and reason == "libraryStarter")
	local plan = assert((Changes.review(find(debugger))))
	assert(plan.connection and plan.connection.link == ref)
	assert(Libraries.setDebugMode(debugger, "Off", "View"))
	assert(not Changes.remove(plan))
	local current = assert((Changes.review(find(debugger))))
	local record = PlaceHistory.record
	PlaceHistory.record = function(action, label, change)
		return record(action, label, function()
			change()
			error('Plugin "ink-luau" was denied script injection permission.')
		end)
	end
	local ok, issue = Changes.remove(current)
	PlaceHistory.record = record
	assert(not ok and issue == "scriptDenied" and ref.Value == debugger and debugger.Parent)
	assert(Changes.remove(current))
	assert(
		not ref.Value and not debugger.Parent and not Setup.debugger(server) and Removal.review()
	)
	History:Undo()
	task.wait()
	assert(ref.Value == debugger and Libraries.debugMode(debugger) == "View")
	History:Redo()
	task.wait()
	assert(not ref.Value and not debugger.Parent)
	local slot = assert(Changes.connection(nil))
	ref.Value = library
	assert(not Changes.install("InkDebugger", slot) and ref.Value == library)
	ref.Value = nil
	assert(Changes.install("InkDebugger", assert(Changes.connection(nil))))
	local replacement = assert(Setup.debugger(server))
	assert(replacement ~= debugger and Libraries.debugMode(replacement) == "Off")
	History:Undo()
	task.wait()
	assert(not ref.Value and not replacement.Parent)
	History:Redo()
	task.wait()
	assert(Setup.debugger(server) == replacement and Removal.review())
end

return function()
	assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
	local plan = Setup.inspect({})
	local npc, server, client, story = plan.npc, plan.server, plan.client, plan.story
	assert(npc and server and client and story and plan.mode == "existing")
	local platform = workspace:FindFirstChild("InkPlatform")
	local library = game:GetService("ReplicatedStorage"):FindFirstChild("InkRoblox")
	local id = story:GetAttribute("InkStarterId")
	assert(id and library and npc:GetAttribute("InkStarterId") == id)
	local saved = Storage.open(story)
	local files = table.clone(saved.files)
	files[saved.main] ..= "\n// Keep this edit"
	Storage.save(files, saved.main, saved.json, saved, nil, nil)
	checkLibraries(server, library, assert(Setup.debugger(server)))
	local snapshot = assert(Removal.review(), "Unable to review original starter")
	local debugger = assert(Setup.debugger(server))
	assert(Libraries.setDebugMode(debugger, "Off", "View"))
	assert(Removal.review(), "Changing debug settings must not block removal")
	assert(Libraries.setDebugMode(debugger, "View", "Off"))
	assert(#snapshot.roots == 2 and snapshot.npc == npc and not snapshot.items[npc])
	local count = 0
	local function rejected()
		assert(not Removal.review() and not Removal.apply(snapshot), "Unsafe script removal")
		assert(npc.Parent and server.Parent and client.Parent and story.Parent)
		assert(story:GetAttribute("InkStarterId") == id)
		count += 1
	end
	local function preserved()
		local current = assert((Removal.review()))
		assert(current.npc == npc and not current.items[npc] and not current.items[story])
		count += 1
	end
	-- Record the fixture edits just as Studio would record moving the character.
	local edits = assert(History:TryBeginRecording("TestStarterEdits"))
	local other = Instance.new("Script")
	other.Name, other.Enabled, other.Parent = server.Name, false, server.Parent
	local review = assert((Removal.review()))
	assert(not review.items[other] and review.items[server], "Adopted a same-name script")
	other:Destroy()
	local original = server.Source
	server.Source ..= "\n-- Custom server"
	rejected()
	server.Source = original
	local duplicate = npc:Clone()
	local inspector = debugger :: ModuleScript
	local originalInspector = inspector.Source
	inspector.Source ..= "\n-- Independent debugger"
	assert(Removal.review(), "A separate library must not block removal")
	inspector.Source = originalInspector
	local link = server:FindFirstChild("Debugger") :: ObjectValue
	link.Value = story
	rejected()
	link.Value = debugger
	duplicate.Parent = workspace
	rejected()
	duplicate:Destroy()
	local extra = Instance.new("Folder")
	extra.Name, extra.Parent = "Custom", npc
	preserved()
	extra:Destroy()
	local head = npc:FindFirstChild("Head")
	assert(head and head:IsA("Part"))
	local color = head.Color
	head.Color = Color3.new()
	preserved()
	head.Color = color
	head:AddTag("Quest")
	preserved()
	head:RemoveTag("Quest")
	npc:SetAttribute("Custom", true)
	preserved()
	npc:SetAttribute("Custom", nil)
	story:SetAttribute("InkExternal", "Rojo")
	rejected()
	story:SetAttribute("InkExternal", nil)
	local source = client.Source
	client.Source = source .. "\n-- Custom"
	rejected()
	client.Source = source
	client:SetAttribute("InkStarterId", "other")
	rejected()
	client:SetAttribute("InkStarterId", id)
	local ref = Instance.new("ObjectValue")
	ref.Value, ref.Parent = head, workspace
	preserved()
	ref.Value = server
	rejected()
	ref:Destroy()
	assert(Removal.review(), "Unmodified starter")
	for _, object in { npc, story, server, client } do
		object:SetAttribute("InkStarterId", nil)
	end
	assert(Removal.review(), "Starter from before installation IDs")
	for _, object in { npc, story, server, client } do
		object:SetAttribute("InkStarterId", id)
	end
	local copy = head:Clone()
	head.Parent = nil
	copy.Parent = npc
	preserved()
	copy:Destroy()
	head.Parent = npc
	npc:PivotTo(npc:GetPivot() * CFrame.new(4, 0, 3) * CFrame.Angles(0, 0.8, 0))
	History:FinishRecording(edits, Enum.FinishRecordingOperation.Commit)
	task.wait()
	preserved()
	local fresh = assert(Removal.review(), "Moved before review")
	local pose = npc:GetPivot()
	assert(Removal.apply(fresh))
	assert(npc.Parent and not server.Parent and not client.Parent)
	assert(not npc:GetAttribute("InkStarter") and not npc:GetAttribute("InkTemplateVersion"))
	assert(story.Parent and library.Parent and (not platform or platform.Parent))
	assert(not story:GetAttribute("InkStarter") and not story:GetAttribute("InkStarterId"))
	assert(Storage.open(story).files[saved.main] == files[saved.main])
	local canUndo, label = History:GetCanUndo()
	assert(canUndo and label == "InkRemoveStarter", tostring(label))
	History:Undo()
	task.wait()
	assert(
		npc.Parent and server.Parent and client.Parent and story:GetAttribute("InkStarterId") == id
	)
	assert(npc:GetPivot():FuzzyEq(pose, 0.0001), "Undo altered the pose")
	assert(Removal.review(), "Undo restored the starter")
	assert(History:GetCanRedo())
	History:Redo()
	task.wait()
	assert(npc.Parent and not server.Parent and not client.Parent and not Setup.canOffer())
	assert(debugger.Parent == game:GetService("ServerScriptService"))
	local nextPlan = Setup.inspect(Libraries.scan())
	assert(nextPlan.mode == "new" and nextPlan.storyName == "Hello 2" and not nextPlan.problem)
	local second, model = Setup.apply(ink, nextPlan)
	assert(second and second.Name == "Hello 2" and model)
	assert(model ~= npc and model.Name ~= npc.Name and npc:GetPivot():FuzzyEq(pose, 0.0001))
	assert((model:GetPivot().Position - pose.Position).Magnitude >= 5)
	assert(second:GetAttribute("InkStarterId") ~= id)
	assert(story.Name == "Hello" and Storage.open(story).files[saved.main] == files[saved.main])
	assert(#Storage.projects() == 2 and library.Parent and (not platform or platform.Parent))
	return count
end
