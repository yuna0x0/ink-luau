--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Run CheckConversion in the isolated overwrite test place in Edit mode.
local History = game:GetService("ChangeHistoryService")
local kit = script.Parent.Kit
local Storage = require(kit.Storage)
local SaveDialog = require(kit.SaveDialog)
local Stories = require(kit.InkRoblox.Stories)
local Language = require(kit.core.Language)
local harness = require(script.Parent.harness)
local stub = "-- An ink file. Its text is in the child `Text`.\n"
	.. "-- With the ink plugin, a double-click opens the ink editor.\nreturn nil\n"

return function()
	assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit() and not Storage.root())
	local t = harness.new()
	local files = {
		["main.ink"] = "Hello\n-> END",
		["港.ink"] = string.rep("世界", 40000),
		["unchanged.ink"] = "Old",
	}
	local previous = Storage.save(files, "main.ink", "last build", nil, "Legacy", nil)
	local folder = previous.folder
	local root = assert(folder.Parent)
	local sources = assert(folder:FindFirstChild("Sources"))
	local compiled = assert(folder:FindFirstChild("Compiled"))
	local direct = assert(sources:FindFirstChild("unchanged.ink"))
	local function wrap(holder: Instance, name: string): StringValue
		local value = assert(sources:FindFirstChild(name))
		assert(value:IsA("StringValue"))
		value.Name = "Text"
		holder.Name = name
		holder.Parent = sources
		value.Parent = holder
		return value
	end
	files["main.ink"] = "-> missing"
	previous = Storage.save(files, "main.ink", nil, previous, nil, nil)
	local fixture = assert(History:TryBeginRecording("InkLegacyFixture"))
	local old = Instance.new("ModuleScript")
	old.Source = stub
	local main = wrap(old, "main.ink")
	local container = Instance.new("Folder")
	local large = wrap(container, "港.ink")
	local chunk = assert(large:FindFirstChild("2"))
	local link = Instance.new("ObjectValue")
	link.Value, link.Parent = folder, root
	local ref = Instance.new("ObjectValue")
	ref.Value, ref.Parent = main, root
	History:FinishRecording(fixture, Enum.FinishRecordingOperation.Commit)

	local function review(): () -> ()
		local revision, update = Storage.reviewOpen(folder)
		assert(update and revision.failed and revision.json == "last build")
		t.equal(revision.files["港.ink"], files["港.ink"])
		return update
	end

	t.test("review is read-only and a legacy project cannot be edited", function()
		review()
		local blocked = Language.text("updateFirst")
		t.throws(blocked, function()
			Storage.open(folder)
		end)
		t.throws(blocked, function()
			Storage.saveFile(
				require(kit.InkRoblox.ink),
				previous,
				files,
				{ ["main.ink"] = "main.ink" },
				"main.ink"
			)
		end)
		t.throws(blocked, function()
			Storage.save(files, previous.main, nil, previous, nil, nil)
		end)
		t.throws(blocked, function()
			Storage.save(files, previous.main, nil, nil, previous.name, previous)
		end)
		t.equal(Storage.saveTarget(previous.name), blocked)
		local shown = false
		SaveDialog(previous.name, function(request)
			shown = true
			t.equal(request.body, blocked)
			t.equal(request.initial, previous.name)
			t.equal(request.submit(previous.name), blocked)
		end, function()
			error("A draft must not overwrite a legacy project")
		end)
		assert(shown)
		t.equal(main.Parent, old)
		t.equal(large.Parent, container)
		t.equal(old.Source, stub)
	end)

	t.test("a late reference or customization prevents the entire conversion", function()
		local apply = review()
		local changes = assert(History:TryBeginRecording("InkLateEdits"))
		local function blocked(key: string)
			t.throws(Language.text(key, { name = "main.ink" }), function()
				apply()
			end)
			t.equal(main.Parent, old)
			t.equal(large.Parent, container)
		end
		ref.Value = old
		blocked("sourceInUse")
		ref.Value = main
		old.Source = "return 5"
		blocked("projectProtected")
		link.Value, ref.Value = nil, nil
		t.throws(Language.text("projectProtected"), function()
			Storage.reviewProject(folder, true)
		end)
		link.Value, ref.Value = folder, main
		old.Source = stub
		local extra = Instance.new("Folder")
		extra.Parent = container
		blocked("projectProtected")
		extra:Destroy()
		container:AddTag("custom")
		blocked("projectProtected")
		container:RemoveTag("custom")
		root:SetAttribute("InkExternal", true)
		blocked("projectProtected")
		root:SetAttribute("InkExternal", nil)
		main.Value = "Other edit"
		blocked("changed")
		main.Value = files["main.ink"]
		local copy = old:Clone()
		old.Parent = nil
		copy.Parent = sources
		t.throws(Language.text("changed"), function()
			apply()
		end)
		copy:Destroy()
		old.Parent = sources
		History:FinishRecording(changes, Enum.FinishRecordingOperation.Commit)
	end)

	t.test("conversion preserves identities, build state and history", function()
		local before = previous.json
		local function converted()
			local _, update = Storage.reviewOpen(folder)
			t.equal(update, nil)
			assert(Storage.unchanged(previous))
			t.equal(main, sources:FindFirstChild("main.ink"))
			t.equal(large, sources:FindFirstChild("港.ink"))
			t.equal(chunk, large:FindFirstChild("2"))
			t.equal(direct, sources:FindFirstChild("unchanged.ink"))
			t.equal(link.Value, folder)
			t.equal(ref.Value, main)
			t.equal(folder:FindFirstChild("Compiled"), compiled)
			t.equal(Storage.open(folder).json, before)
			t.equal(assert(Stories.inspect(folder)).compileFailed, true)
			local owner, name = Stories.locate(chunk)
			t.equal(owner, folder)
			t.equal(name, "港.ink")
		end
		local apply = review()
		apply()
		converted()
		task.wait()
		local can, action = History:GetCanUndo()
		assert(can and action == "InkUpdateProject", tostring(action))
		History:Undo()
		task.wait()
		t.equal(main.Parent, old)
		t.equal(main.Name, "Text")
		t.equal(large.Parent, container)
		t.equal(old.Parent, sources)
		t.equal(old.Source, stub)
		review()
		t.throws(Language.text("updateFirst"), function()
			Storage.save(files, previous.main, nil, previous, nil, nil)
		end)
		History:Redo()
		task.wait()
		converted()
		t.throws(Language.text("changed"), function()
			apply()
		end)
	end)
	root:Destroy()
	local passed, failures = t.finish()
	assert(#failures == 0, table.concat(failures, "\n"))
	return passed
end
