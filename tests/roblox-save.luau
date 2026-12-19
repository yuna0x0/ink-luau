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
local ProjectWatch = require(kit.ProjectWatch)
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
		assert(existing:IsA("StringValue"))
		t.equal(sources:FindFirstChild("main.ink"), existing)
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
	t.test("all new sources are text, including setup and single-file saves", function()
		local entry = "港.ink"
		local files = { [entry] = "Hi\n-> END", ["large.ink"] = string.rep("世界", 40000) }
		local function check(project: Folder)
			local sources = assert(project:FindFirstChild("Sources"))
			for _, source in sources:GetChildren() do
				assert(source:IsA("StringValue"))
			end
			t.equal(project:FindFirstChildWhichIsA("LuaSourceContainer", true), nil)
			assert(not sources:FindFirstChildOfClass("Folder"))
			return sources
		end
		local staged = Storage.prepare("Example", files, entry, "story")
		check(staged)
		staged:Destroy()
		local revision = Storage.save(files, entry, "story", nil, "Plain", nil)
		local sources = check(revision.folder)
		local large = assert(sources:FindFirstChild("large.ink"))
		t.equal(#large:GetChildren(), 1)
		t.equal(Storage.open(revision.folder).files["large.ink"], files["large.ink"])
		files["large.ink"] = "Short"
		local again = Storage.save(files, entry, "updated", revision, nil, nil)
		t.equal(sources:FindFirstChild("large.ink"), large)
		t.equal(#large:GetChildren(), 0)
		files["extra.ink"] = "New"
		local single = Storage.saveFile(require(kit.InkRoblox.ink), again, files, {}, "extra.ink")
		check(single.folder)
		local restored = Storage.open(single.folder)
		t.equal(restored.files["extra.ink"], "New")
		t.equal(restored.failed, false)
		assert(restored.json and restored.json ~= "updated")
		Storage.renameProject(restored, "Renamed")
		Storage.deleteProject(Storage.open(restored.folder))
	end)
	-- The shape a file sync tool writes: sources only, bytes as they are on disk.
	local function syncedProject(): (Folder, Folder, StringValue)
		local synced = Instance.new("Folder")
		synced.Name = "Synced"
		synced:SetAttribute("InkProject", true)
		synced:SetAttribute("InkProjectVersion", 1)
		synced:SetAttribute("InkMain", "main.ink")
		local sources = Instance.new("Folder")
		sources.Name = "Sources"
		sources.Parent = synced
		local main = Instance.new("StringValue")
		main.Name = "main.ink"
		main.Value = "\239\187\191Hi\r\n-> END\r\n"
		main.Parent = sources
		synced.Parent = root
		return synced, sources, main
	end
	t.test("a project written by a sync tool opens and gets its build on save", function()
		local synced, _, main = syncedProject()
		local opened = Storage.open(synced)
		t.equal(opened.files["main.ink"], "Hi\n-> END\n")
		t.equal(opened.json, nil)
		t.equal(opened.failed, true)
		t.equal(Storage.unchanged(opened), true)
		local stored = Storage.save(opened.files, "main.ink", "story", opened, nil, nil)
		t.equal(stored.failed, false)
		t.equal(main.Value, "Hi\n-> END\n")
		t.equal(Storage.open(synced).json, "story")
		synced:Destroy()
	end)
	t.test("a build alone is written without a change to the stored sources", function()
		local synced, _, main = syncedProject()
		local raw = main.Value
		local opened = Storage.open(synced)
		local built = Storage.build(opened, "first")
		t.equal(built.json, "first")
		t.equal(built.failed, false)
		t.equal(main.Value, raw)
		t.equal(synced:GetAttribute("InkCompileFailed"), nil)
		t.equal(Storage.unchanged(built), true)
		t.equal(Storage.open(synced).json, "first")
		-- A revision that is no longer the stored one is refused.
		local ok = pcall(Storage.build, opened, "second")
		t.equal(ok, false)
		t.equal(Storage.open(synced).json, "first")
		built = Storage.build(built, "second")
		t.equal(built.json, "second")
		-- Sources that do not compile keep the last build and mark it.
		local failed = Storage.build(built, nil)
		t.equal(failed.json, "second")
		t.equal(failed.failed, true)
		t.equal(synced:GetAttribute("InkCompileFailed"), true)
		t.equal(Storage.open(synced).json, "second")
		t.equal(Storage.unchanged(failed), true)
		t.equal(Storage.build(failed, "second").failed, false)
		t.equal(synced:GetAttribute("InkCompileFailed"), nil)
		synced:SetAttribute("InkExternal", true)
		ok = pcall(function()
			Storage.build(Storage.open(synced), "third")
		end)
		t.equal(ok, false)
		synced:SetAttribute("InkExternal", nil)
		t.equal(Storage.open(synced).json, "second")
		synced:Destroy()
	end)
	t.test("changes made outside the editor are reported to the open project", function()
		local synced, sources, main = syncedProject()
		local widget = Instance.new("ScreenGui")
		local count, ready = 0, true
		local watch = ProjectWatch.new(widget, function()
			if ready then
				count += 1
			end
			return ready
		end)
		local function settle(expected: number)
			task.wait(0.25)
			t.equal(count, expected)
		end
		watch.follow(synced)
		settle(0)
		main.Value = "One"
		main.Value = "Two"
		settle(1)
		local added = Instance.new("StringValue")
		added.Name = "more.ink"
		added.Parent = sources
		settle(2)
		added.Value = "More"
		settle(3)
		added.Name = "other.ink"
		settle(4)
		added:Destroy()
		settle(5)
		synced:SetAttribute("InkMain", "other.ink")
		settle(6)
		-- A hidden widget catches up once when it is shown again.
		widget.Enabled = false
		main.Value = "Three"
		main.Value = "Four"
		settle(6)
		widget.Enabled = true
		settle(7)
		-- A busy editor is asked again.
		ready = false
		main.Value = "Five"
		settle(7)
		ready = true
		settle(8)
		watch.follow(nil)
		main.Value = "Six"
		settle(8)
		watch.follow(synced)
		watch.stop()
		main.Value = "Seven"
		settle(8)
		widget:Destroy()
		synced:Destroy()
	end)
	root:Destroy()
	local passed, failures = t.finish()
	assert(#failures == 0, table.concat(failures, "\n"))
	return passed
end
