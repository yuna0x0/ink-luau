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
local Setup = require(kit.PlaceSetup)
local Removal = require(kit.StarterRemoval)
local Storage = require(kit.Storage)
local ink = require(kit.InkRoblox.ink)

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
	local snapshot = assert(Removal.review(), "Unable to review original starter")
	local debugger = assert(Setup.debugger(server))
	assert(Libraries.setDebugMode(debugger, "Off", "View"))
	assert(Removal.review(), "Changing debug settings must not block removal")
	assert(Libraries.setDebugMode(debugger, "View", "Off"))
	assert(#snapshot.roots == 3 and snapshot.roots[1] == npc)
	local count = 0
	local function rejected()
		assert(not Removal.review(), "Review should be blocked")
		assert(not Removal.apply(snapshot), "Stale confirmation")
		assert(npc.Parent and server.Parent and client.Parent and story.Parent)
		assert(story:GetAttribute("InkStarterId") == id)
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
	rejected()
	extra:Destroy()
	local head = npc:FindFirstChild("Head")
	assert(head and head:IsA("Part"))
	local color = head.Color
	head.Color = Color3.new()
	rejected()
	head.Color = color
	head:AddTag("Quest")
	rejected()
	head:RemoveTag("Quest")
	npc:SetAttribute("Custom", true)
	rejected()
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
	assert(Removal.review() and not Removal.apply(snapshot), "Replaced item")
	copy:Destroy()
	head.Parent = npc
	npc:PivotTo(npc:GetPivot() * CFrame.new(4, 0, 3) * CFrame.Angles(0, 0.8, 0))
	History:FinishRecording(edits, Enum.FinishRecordingOperation.Commit)
	task.wait()
	assert(not Removal.apply(snapshot), "Moved after review")
	local fresh = assert(Removal.review(), "Moved before review")
	local pose = npc:GetPivot()
	assert(Removal.apply(fresh))
	assert(not (npc.Parent or server.Parent or client.Parent))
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
	assert(not npc.Parent and not server.Parent and not client.Parent and not Setup.canOffer())
	assert(debugger.Parent == game:GetService("ServerScriptService"))
	local nextPlan = Setup.inspect(Libraries.scan())
	assert(nextPlan.mode == "new" and nextPlan.storyName == "Hello 2" and not nextPlan.problem)
	local second, model = Setup.apply(ink, nextPlan)
	assert(second and second.Name == "Hello 2" and model)
	assert(second:GetAttribute("InkStarterId") ~= id)
	assert(story.Name == "Hello" and Storage.open(story).files[saved.main] == files[saved.main])
	assert(#Storage.projects() == 2 and library.Parent and (not platform or platform.Parent))
	return count
end
