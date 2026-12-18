--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- In Edit mode in the isolated tests/overwrite.project.json place:
-- require(game.ServerStorage.CheckSave)()
local server = game:GetService("ServerStorage")
local harness = require(script.Parent.harness)
local kit = script.Parent.Kit
local Language = require(kit.core.Language)
local SaveDialog = require(kit.SaveDialog)
local Storage = require(kit.Storage)

return function()
	assert(
		game.PlaceId == 0 and game:GetService("RunService"):IsEdit(),
		"Use a local place in Edit mode"
	)
	assert(not server:FindFirstChild("InkStories"), "Use an empty test place")
	local t = harness.new()
	local name = "港 100% 🏝️"
	local saved = { ["main.ink"] = "Old", ["removed.ink"] = "Old only" }
	local draft = { ["main.ink"] = "Edited", ["港.ink"] = "Entry" }
	local initial = Storage.save(saved, "main.ink", "previous", nil, name, nil)
	local folder = initial.folder
	local root = assert(folder.Parent, "Project missing from place")

	local function prompt(input: string?)
		local request
		local function show(value)
			request = value
		end
		local function save(target, replacement)
			Storage.save(draft, "港.ink", "updated", nil, target, replacement)
			return nil
		end
		local problem = SaveDialog(input, show, save)
		assert(not problem, problem or "Unable to save")
		return assert(request, "Expected a dialog")
	end

	for locale, texts in Language.all do
		t.test("overwrite confirmation in " .. locale, function()
			Language.use(locale)
			local request = prompt(name)
			t.equal(request.danger, true)
			t.equal(request.body, name)
			t.equal(request.title, texts.overwriteTitle)
			t.equal(request.warning, texts.overwriteWarning)
			t.equal(request.confirm, texts.overwrite)
			t.equal(request.alternative.label, texts.saveAs)
			t.equal(request.alternative.request.initial, name)
			local same = prompt(nil).submit("  " .. name .. "  ")
			t.equal(same.danger, true)
			t.equal(same.body, name)
			t.equal(Storage.unchanged(initial), true)
			t.equal(request.submit(nil), nil)
			local replaced = Storage.open(folder)
			t.equal(replaced.main, "港.ink")
			t.equal(replaced.files["removed.ink"], nil)
			t.equal(replaced.files["港.ink"], "Entry")
			initial = Storage.save(saved, "main.ink", "previous", replaced, name, nil)
		end)
	end
	Language.use("en")

	t.test("save a separate copy", function()
		local naming = prompt(name).alternative.request
		t.equal(naming.submit("bad/name"), Language.text("badProjectName"))
		t.equal(naming.submit("Copy"), nil)
		t.equal(Storage.open(root:FindFirstChild("Copy") :: Folder).main, "港.ink")
		t.equal(Storage.unchanged(initial), true)
	end)
	t.test("only a unique, marked, readable project can be replaced", function()
		local other = Instance.new("Folder")
		other.Name = "Unrelated"
		other.Parent = root
		t.equal(prompt("Unrelated").danger, nil)
		other:SetAttribute("InkProject", true)
		t.equal(prompt("Unrelated").danger, nil)
		other.Name = name
		t.equal(prompt(name).danger, nil)
		other:Destroy()
		t.equal(Storage.validateName(name) ~= nil, true)
		t.equal(Storage.unchanged(initial), true)
	end)
	t.test("an unrelated child blocks removal of a saved file", function()
		local request = prompt(name)
		local sources = folder:FindFirstChild("Sources") :: Folder
		local extra = Instance.new("Folder")
		extra.Parent = sources:FindFirstChild("removed.ink")
		t.equal(prompt(name).danger, nil)
		t.throws(Language.text("changed"), function()
			request.submit(nil)
		end)
		t.equal(extra:IsDescendantOf(folder), true)
		extra:Destroy()
	end)
	t.test("a duplicate introduced during confirmation blocks the save", function()
		local request = prompt(name)
		local duplicate = folder:Clone()
		duplicate.Parent = root
		t.throws(Language.text("projectExists", { name = name }), function()
			request.submit(nil)
		end)
		duplicate:Destroy()
		t.equal(Storage.unchanged(initial), true)
	end)
	t.test("a change after confirmation opened cancels the write", function()
		local pending = prompt(name)
		local compiled = folder:FindFirstChild("Compiled") :: StringValue
		compiled.Value = "another edit"
		t.throws(Language.text("changed"), function()
			pending.submit(nil)
		end)
		local current = Storage.open(folder)
		t.equal(current.json, "another edit")
		t.equal(current.files["main.ink"], "Old")
		t.equal(current.files["removed.ink"], "Old only")
	end)
	t.test("overwrite in place and preserve the last build on a compile error", function()
		local sources = assert(folder:FindFirstChild("Sources"), "Missing Sources")
		local existing = assert(sources:FindFirstChild("main.ink"), "Missing source")
		t.equal(prompt(name).submit(nil), nil)
		local changed = Storage.open(folder)
		t.equal(changed.main, "港.ink")
		t.equal(changed.files["main.ink"], "Edited")
		t.equal(changed.files["removed.ink"], nil)
		t.equal(changed.json, "updated")
		if existing:IsA("ModuleScript") then
			t.equal(sources:FindFirstChild("main.ink"), existing)
		end
		local failed = Storage.save(saved, "main.ink", nil, nil, name, changed)
		t.equal(failed.folder, folder)
		t.equal(failed.failed, true)
		t.equal(Storage.open(folder).json, "updated")
	end)
	t.test("a new folder with the same name cannot inherit approval", function()
		local request = prompt(name)
		folder.Parent = nil
		local other = Storage.save(saved, "main.ink", "previous", nil, name, nil)
		t.throws(Language.text("changed"), function()
			request.submit(nil)
		end)
		t.equal(Storage.unchanged(other), true)
		folder:Destroy()
	end)
	t.test("folder-only saves reopen without creating any scripts", function()
		local copy = kit.Storage:Clone()
		copy.Parent = kit
		local only: typeof(Storage) = (require :: any)(copy)
		t.equal(only.needsScript(nil, draft), true)
		only.useFolders()
		t.equal(only.needsScript(nil, draft), false)
		local revision = only.save(draft, "港.ink", "story", nil, "Folder test", nil)
		t.equal(only.hasFolders(revision.folder), true)
		t.equal(revision.folder:FindFirstChildWhichIsA("ModuleScript", true), nil)
		local opened = only.open(revision.folder)
		t.equal(opened.main, "港.ink")
		t.equal(opened.json, "story")
		t.equal(opened.files["main.ink"], "Edited")
		t.equal(opened.files["港.ink"], "Entry")
		copy:Destroy()
	end)
	root:Destroy()
	local passed, failures = t.finish()
	assert(#failures == 0, table.concat(failures, "\n"))
	return passed
end
