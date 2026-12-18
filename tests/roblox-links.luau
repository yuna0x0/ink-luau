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
local Language = require(kit.core.Language)
local Removal = require(kit.StarterRemoval)

local function deletionHint(folder: Folder): string?
	return (Links.deletionHint(folder))
end

local function undo(action: string)
	task.wait()
	local can, name = History:GetCanUndo()
	assert(can and name == action, tostring(name))
	History:Undo()
	task.wait()
end

-- The picker needs the same guidance at review and when a link appears later.
local function blocked(folder: Folder, expected: string)
	local revision = Storage.open(folder)
	local reviewed, warning = pcall(Storage.reviewProject, folder, true, revision, deletionHint)
	assert(not reviewed and tostring(warning) == expected, tostring(warning))
	local deleted, problem = pcall(Storage.deleteProject, revision, deletionHint)
	assert(not deleted and problem == expected and Storage.unchanged(revision), tostring(problem))
end

local function hint(key: string): string
	local t = Language.text
	local starter = t("project") .. " > " .. t("starterSetup")
	return t(key, {
		starter = starter,
		links = t("linkedStories"),
		remove = t("removeStarter"),
		path = starter .. " > " .. t("linkedStories"),
		unlink = t("unlinkStory"),
	})
end

return function()
	assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
	local plan = assert(Setup.existing())
	local handler, original, npc = assert(plan.server), assert(plan.story), assert(plan.npc)
	local owner = assert(handler:GetAttribute("InkStarterId"))
	local first = assert(Links.bindings(handler)[1])
	assert(first.id == "Main" and first.actor == npc and first.project == original)
	assert(Links.remove(handler, first) == "linkRequired")
	for locale in Language.all do
		Language.use(locale)
		blocked(original, hint("deleteLastStory"))
	end
	Language.use("en")
	local saved = Storage.open(original)
	local second = Storage.prepare("Bakery", saved.files, saved.main, assert(saved.json))
	second.Parent = original.Parent
	assert(not Links.deletionHint(second))
	local reviewed = Storage.reviewProject(second, true, nil, deletionHint)
	assert(not Links.add(handler, second, nil, "Bakery"))
	local ok, reason = pcall(Storage.deleteProject, reviewed, deletionHint)
	assert(not ok and reason == hint("deleteLinkedStory") and second.Parent)
	for locale in Language.all do
		Language.use(locale)
		blocked(original, hint("deleteLinkedStory"))
		blocked(second, hint("deleteLinkedStory"))
	end
	Language.use("en")
	local bindings = Links.bindings(handler)
	local main, bakery = bindings[1], bindings[2]
	local prompt = bakery.prompt
	assert(prompt and prompt:IsA("ProximityPrompt"))
	local actor = assert(prompt:FindFirstAncestorOfClass("Model"))
	assert(#bindings == 2 and Links.removable(handler, bindings)[main.source])
	local talk = assert(npc:FindFirstChildWhichIsA("ProximityPrompt", true))
	local client = assert(plan.client)
	local function removeAll(detached: boolean)
		local before = Links.bindings(handler)
		local review = assert((Removal.review()))
		assert(#review.links == #before and #review.roots == 2)
		assert(review.items[bakery.source] and review.items[assert(bakery.reference)])
		assert(not review.items[actor] and not review.items[second])
		assert(Removal.apply(review))
		local function removed()
			assert(not handler.Parent and not client.Parent and not Setup.existing())
			assert(original.Parent and second.Parent and actor.Parent and prompt.Parent)
			assert(npc.Parent and not original:GetAttribute("InkStarterId"))
			assert(
				not npc:GetAttribute("InkStarterId") and not npc:GetAttribute("InkTemplateVersion")
			)
			assert(not Links.deletionHint(original) and not Links.deletionHint(second))
		end
		removed()
		undo("InkRemoveStarter")
		local current = assert(Setup.existing())
		assert(
			current.detached == detached and current.server == handler and current.client == client
		)
		assert((original:GetAttribute("InkStarterId") == owner) == not detached)
		assert((npc:GetAttribute("InkStarterId") == owner) == not detached)
		local restored = Links.bindings(handler)
		assert(#restored == #before)
		for index, link in before do
			local after = restored[index]
			assert(after.source == link.source and after.reference == link.reference)
			assert(
				after.id == link.id
					and after.project == link.project
					and after.prompt == link.prompt
			)
		end
		assert(History:GetCanRedo())
		History:Redo()
		task.wait()
		removed()
		undo("InkRemoveStarter")
	end
	removeAll(false)
	second.Name = "Boulangerie"
	local edits = assert(History:TryBeginRecording("InkBrokenLinkTest"))
	handler.Enabled = false
	blocked(original, hint("deleteStarterLocked"))
	handler.Enabled = true
	prompt.Enabled = false
	blocked(original, hint("deleteNeedsStory"))
	assert(not Links.removable(handler, Links.bindings(handler))[main.source])
	assert(Links.remove(handler, main) == "linkRequired")
	prompt.Enabled = true
	local compiled = second:FindFirstChild("Compiled") :: StringValue
	local json = compiled.Value
	compiled.Value = "invalid"
	blocked(original, hint("deleteNeedsStory"))
	assert(Links.remove(handler, main) == "linkRequired")
	assert(Removal.review(), "A broken link should not prevent removing the starter")
	talk.Enabled = false
	for locale in Language.all do
		Language.use(locale)
		blocked(original, hint("deleteNeedsStory"))
		blocked(second, hint("deleteNeedsStory"))
	end
	Language.use("en")
	local allowed = Links.removable(handler, Links.bindings(handler))
	assert(not allowed[main.source] and not allowed[bakery.source])
	assert(Links.remove(handler, bakery) == "linkRequired")
	local frozen = assert((Removal.review()))
	local target = assert(bakery.reference)
	target.Value = nil
	assert(Removal.review() and not Removal.apply(frozen))
	target.Value = prompt
	local extraLink = Links.reference(owner :: string, "Extra", nil, nil)
	extraLink.Parent = bakery.source.Parent
	assert(Removal.review() and not Removal.apply(frozen))
	extraLink:Destroy()
	bakery.source:SetAttribute("Custom", true)
	assert(not Removal.review())
	bakery.source:SetAttribute("Custom", nil)
	local part = talk.Parent
	talk.Parent = nil
	assert(assert(Setup.existing()).missingTarget and Removal.review())
	talk.Parent = part
	History:FinishRecording(edits, Enum.FinishRecordingOperation.Commit)
	removeAll(false)
	assert(not talk.Enabled and compiled.Value == "invalid")
	edits = assert(History:TryBeginRecording("InkRestoreLinkTest"))
	talk.Enabled = true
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
		assert(not Links.deletionHint(original))
		blocked(second, hint("deleteLastStory"))
		assert(left[1].prompt == prompt and not Links.removable(handler, left)[bakery.source])
		assert(Links.remove(handler, bakery) == "linkRequired")
		assert(Links.remove(handler, main) == "starterChanged")
	end
	check()
	undo("InkStoryLink")
	assert(Setup.inspect({}).story == original and old.Value == npc)
	blocked(original, hint("deleteLinkedStory"))
	assert(
		npc:GetAttribute("InkStarterId") == owner and original:GetAttribute("InkStarterId") == owner
	)
	assert(History:GetCanRedo())
	History:Redo()
	task.wait()
	check()
	assert(not Links.add(handler, original, talk, original.Name))
	removeAll(true)
	local reconnected = Links.list(handler)[2]
	assert(reconnected.project == original and not Links.remove(handler, reconnected))
	assert(not Links.add(handler, original, nil, original.Name))
	local added = Links.list(handler)[2]
	assert(added.prompt and added.prompt ~= talk)
	undo("InkStoryLink")
	check()
	local snapshot = assert((Removal.review()))
	assert(#snapshot.roots == 2 and not snapshot.npc and not snapshot.story)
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
	Storage.deleteProject(Storage.open(second), deletionHint)
	assert(not second.Parent and not handler.Parent)
	undo("InkDeleteProject")
	assert(second.Parent and not handler.Parent)
	undo("InkRemoveStarter")
	check()
	return "Single and multiple links, detached Main, broken stories, stale review, removal, undo and redo"
end
