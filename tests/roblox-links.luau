--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Run after CheckSetup in a disposable Edit-mode place.
local History = game:GetService("ChangeHistoryService")
local kit = script.Parent.Kit
local Setup = require(kit.PlaceSetup)
local Storage = require(kit.Storage)
local Links = require(kit.StoryLinks)
local Removal = require(kit.StarterRemoval)

local function undo(action: string)
	task.wait()
	local can, name = History:GetCanUndo()
	assert(can and name == action, tostring(name))
	History:Undo()
	task.wait()
end

return function()
	assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
	local plan = assert(Setup.existing())
	local handler, original, npc = assert(plan.server), assert(plan.story), assert(plan.npc)
	local owner = assert(handler:GetAttribute("InkStarterId"))
	local first = assert(Links.bindings(handler)[1])
	assert(first.id == "Main" and first.actor == npc and first.project == original)
	assert(Links.remove(handler, first) == "linkRequired")
	local saved = Storage.open(original)
	local second = Storage.prepare("Bakery", saved.files, saved.main, assert(saved.json))
	second.Parent = original.Parent
	assert(not Links.add(handler, second, nil, "Bakery"))
	local bindings = Links.bindings(handler)
	local main, bakery = bindings[1], bindings[2]
	local prompt = bakery.prompt
	assert(prompt and prompt:IsA("ProximityPrompt"))
	local actor = assert(prompt:FindFirstAncestorOfClass("Model"))
	assert(#bindings == 2 and Links.removable(handler, bindings)[main.source])
	assert(not Removal.review())
	second.Name = "Boulangerie"
	local edits = assert(History:TryBeginRecording("InkBrokenLinkTest"))
	prompt.Enabled = false
	assert(not Links.removable(handler, Links.bindings(handler))[main.source])
	assert(Links.remove(handler, main) == "linkRequired")
	prompt.Enabled = true
	local compiled = second:FindFirstChild("Compiled") :: StringValue
	local json = compiled.Value
	compiled.Value = "invalid"
	assert(Links.remove(handler, main) == "linkRequired")
	compiled.Value = json
	second:SetAttribute("InkCompileFailed", true)
	assert(Links.remove(handler, main) == "linkRequired")
	second:SetAttribute("InkCompileFailed", nil)
	main.source:SetAttribute("Custom", true)
	assert(Links.remove(handler, main) == "starterChanged")
	main.source:SetAttribute("Custom", nil)
	local old = assert(main.reference)
	old.Value = actor
	assert(Links.remove(handler, main) == "starterChanged")
	old.Value = npc
	History:FinishRecording(edits, Enum.FinishRecordingOperation.Commit)
	assert(not Links.remove(handler, main))
	local function check()
		local current = assert(Setup.existing())
		assert(current.detached and not current.problem and not current.npc and not current.story)
		assert(npc.Parent and original.Parent and not npc:GetAttribute("InkStarter"))
		assert(
			not original:GetAttribute("InkStarterId") and not npc:GetAttribute("InkTemplateVersion")
		)
		assert(not old.Value and not main.source.Value)
		local left = Links.bindings(handler)
		assert(#left == 1 and left[1].id == "Bakery" and left[1].project == second)
		assert(left[1].prompt == prompt and not Links.removable(handler, left)[bakery.source])
		assert(Links.remove(handler, bakery) == "linkRequired")
		assert(Links.remove(handler, main) == "starterChanged")
	end
	check()
	undo("InkStoryLink")
	assert(Setup.inspect({}).story == original and old.Value == npc)
	assert(
		npc:GetAttribute("InkStarterId") == owner and original:GetAttribute("InkStarterId") == owner
	)
	assert(History:GetCanRedo())
	History:Redo()
	task.wait()
	check()
	local talk = assert(npc:FindFirstChildWhichIsA("ProximityPrompt", true))
	assert(not Links.add(handler, original, talk, original.Name))
	assert(not Removal.review())
	local reconnected = Links.list(handler)[2]
	assert(reconnected.project == original and not Links.remove(handler, reconnected))
	assert(not Links.add(handler, original, nil, original.Name))
	local added = Links.list(handler)[2]
	assert(added.prompt and added.prompt ~= talk)
	undo("InkStoryLink")
	check()
	local snapshot = assert((Removal.review()))
	assert(#snapshot.roots == 2 and snapshot.scriptsOnly and not snapshot.pivot)
	local ref = assert(bakery.reference)
	ref.Value = talk
	assert(not Removal.apply(snapshot))
	ref.Value = prompt
	local extra = Instance.new("Folder")
	extra.Parent = bakery.source
	assert(not Removal.review())
	extra:Destroy()
	assert(Removal.apply(assert((Removal.review()))))
	assert(not handler.Parent and actor.Parent and npc.Parent and original.Parent and second.Parent)
	assert(prompt.Parent and talk.Parent and not Setup.existing())
	undo("InkRemoveStarter")
	check()
	return "Main, last link, stale review, relink, removal, undo and redo"
end
