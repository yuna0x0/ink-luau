--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Run CheckProjects in a fresh tests/overwrite.project.json place in Edit mode.
local History = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local server = game:GetService("ServerStorage")
local harness = require(script.Parent.harness)
local kit = script.Parent.Kit
local Language = require(kit.core.Language)
local Projects = require(kit.Projects)
local Links = require(kit.StoryLinks)
local Storage = require(kit.Storage)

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

return function()
	assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
	assert(not Storage.root() and not server:FindFirstChild("InkStories"))
	local t = harness.new()
	local files = { ["main.ink"] = "Hello", ["next.ink"] = "World" }
	local first = Storage.save(files, "main.ink", "build", nil, "A", nil)
	local root = assert(first.folder.Parent)
	root.Name = "Dialogue"
	local saved = Storage.save(files, "next.ink", nil, nil, "B", nil)
	local folder = saved.folder
	local sources = assert(folder:FindFirstChild("Sources"))
	local file = assert(sources:FindFirstChild("main.ink"))

	Selection:Set({ file })
	for locale in Language.all do
		t.test("open project in " .. locale, function()
			Language.use(locale)
			local frame = Instance.new("Frame")
			local function unexpected(): ()
				error("Listing changed the project")
			end
			local picker = Projects(frame, {
				open = unexpected,
				current = function()
					return first, "Draft", true
				end,
				confirm = unexpected,
				changed = unexpected,
				manage = unexpected,
			})
			picker.show()
			local panel = frame:FindFirstChild("Panel", true) :: Frame
			local list = panel:FindFirstChild("List") :: ScrollingFrame
			t.equal(
				(panel:FindFirstChild("Location") :: TextLabel).Text,
				"ServerStorage > Dialogue"
			)
			t.equal((panel:FindFirstChild("Title") :: TextLabel).Text, Language.text("openProject"))
			t.equal(#list:GetChildren(), 2)
			local selected = list:GetChildren()[1]
			t.equal((selected:FindFirstChild("ProjectName", true) :: TextLabel).Text, folder.Name)
			t.equal((selected:FindFirstChild("File", true) :: TextLabel).Text, file.Name)
			assert(list:FindFirstChild("Current", true))
			for _, row in list:GetChildren() do
				for _, key in { "Open", "rename", "delete" } do
					local action = row:FindFirstChild(key)
					assert(action and action:IsA("TextButton"))
				end
			end
			local filter = panel:FindFirstChild("filterProjects") :: TextBox
			filter.Text = "b"
			picker.refresh()
			t.equal(#list:GetChildren(), 1)
			t.equal((list:FindFirstChild("ProjectName", true) :: TextLabel).Text, "B")
			t.equal(list:FindFirstChild("Current", true), nil)
			filter.Text = "absent"
			picker.refresh()
			t.equal(list.Visible, false)
			t.equal((panel:FindFirstChild("Message") :: TextLabel).Text, Language.text("noMatches"))
			frame:Destroy()
		end)
	end
	Selection:Set({})
	Language.use("en")

	t.test("invalid names and collisions", function()
		for _, name in { "A", "bad/name", string.rep("港", 34), "" } do
			local reason = assert(Storage.validateName(name, folder))
			t.throws(reason, function()
				Storage.renameProject(saved, name)
			end)
		end
		t.equal(folder.Name, "B")
	end)
	t.test("rename preserves references and failed builds", function()
		local ref = Instance.new("ObjectValue")
		ref.Value, ref.Parent = folder, server
		Storage.renameProject(saved, "港 100% 🌙")
		t.equal(folder.Name, "港 100% 🌙")
		t.equal(ref.Value, folder)
		t.equal(sources:FindFirstChild(file.Name), file)
		t.equal(Storage.sameContents(saved, Storage.open(folder)), true)
		undo("InkRenameProject")
		t.equal(Storage.unchanged(saved), true)
		History:Redo()
		task.wait()
		t.equal(folder.Name, "港 100% 🌙")
		t.equal(ref.Value, folder)
		ref:Destroy()
		saved = Storage.open(folder)
	end)
	t.test("new links block deletion at confirmation", function()
		local previous = Storage.reviewProject(folder, true)
		local ref = Instance.new("ObjectValue")
		ref.Parent = server
		for _, target in { folder, file } do
			ref.Value = target
			t.throws(Language.text("projectInUse"), function()
				Storage.deleteProject(previous, deletionHint)
			end)
		end
		ref:Destroy()
		folder:SetAttribute("InkStarter", true)
		t.throws(Language.text("projectInUse"), function()
			Storage.deleteProject(previous, deletionHint)
		end)
		folder:SetAttribute("InkStarter", nil)
		t.equal(folder.Parent, root)
	end)
	t.test("custom content and external ownership", function()
		local extra = Instance.new("Folder")
		extra.Parent = folder
		t.throws(Language.text("projectProtected"), function()
			Storage.deleteProject(saved)
		end)
		extra:Destroy()
		root:SetAttribute("InkExternal", "Rojo")
		t.throws(Language.text("projectProtected"), function()
			Storage.renameProject(saved, "Other")
		end)
		root:SetAttribute("InkExternal", nil)
		t.equal(Storage.unchanged(saved), true)
	end)
	t.test("protect metadata and edited stubs added after review", function()
		local reviewed = Storage.reviewProject(folder, true)
		local function reject()
			t.throws(Language.text("projectProtected"), function()
				Storage.deleteProject(reviewed)
			end)
			t.equal(folder.Parent, root)
		end
		file:SetAttribute("Owner", "custom")
		reject()
		file:SetAttribute("Owner", nil)
		sources:AddTag("Preserve")
		reject()
		sources:RemoveTag("Preserve")
		if file:IsA("ModuleScript") then
			local stub = file.Source
			file.Source = "-- edited"
			reject()
			file.Source = stub
		end
		t.equal(Storage.unchanged(saved), true)
	end)
	t.test("a stale open project must be reviewed again", function()
		folder.Name = "Moved"
		for _, deleting in { false, true } do
			t.throws(Language.text("changed"), function()
				Storage.reviewProject(folder, deleting, saved)
			end)
		end
		folder.Name = saved.name
		t.equal(Storage.unchanged(saved), true)
	end)
	t.test("changed source and replaced folder", function()
		local text = file:FindFirstChild("Text") :: StringValue
		local old = text.Value
		text.Value = "Changed"
		t.throws(Language.text("changed"), function()
			Storage.deleteProject(saved)
		end)
		text.Value = old
		local copy = folder:Clone()
		folder.Parent = nil
		copy.Parent = root
		t.throws(Language.text("changed"), function()
			Storage.renameProject(saved, "Other")
		end)
		t.throws(Language.text("changed"), function()
			Storage.deleteProject(saved)
		end)
		t.equal(copy.Parent, root)
		copy:Destroy()
		folder.Parent = root
	end)
	t.test("ambiguous projects and roots block changes", function()
		local duplicate = folder:Clone()
		duplicate.Parent = root
		t.throws(Language.text("projectExists", { name = folder.Name }), function()
			Storage.deleteProject(saved)
		end)
		duplicate:Destroy()
		local second = Instance.new("Folder")
		second.Name, second.Parent = "InkStories", server
		t.throws(Language.text("changed"), function()
			Storage.renameProject(saved, "Other")
		end)
		t.throws(Language.text("changed"), function()
			Storage.deleteProject(saved)
		end)
		second:Destroy()
		t.equal(Storage.unchanged(saved), true)
	end)
	t.test("delete, Undo and Redo leave sibling projects intact", function()
		local story = Storage.save(files, "main.ink", "json", nil, "Story", nil)
		Storage.deleteProject(story)
		t.equal(story.folder.Parent, nil)
		t.equal(#Storage.projects(), 2)
		undo("InkDeleteProject")
		t.equal(Storage.unchanged(story), true)
		History:Redo()
		task.wait()
		t.equal(story.folder.Parent, nil)
		t.equal(Storage.unchanged(first), true)
		t.equal(Storage.unchanged(saved), true)
	end)
	t.test("folder-only projects and the empty list", function()
		local copy = kit.Storage:Clone()
		copy.Parent = kit
		local only: typeof(Storage) = (require :: any)(copy)
		only.useFolders()
		local project = only.save(files, "main.ink", nil, nil, "Folder", nil)
		Storage.renameProject(project, "Renamed")
		Storage.deleteProject(Storage.open(project.folder))
		Storage.deleteProject(first)
		Storage.deleteProject(saved)
		t.equal(Storage.root(), root)
		t.equal(#Storage.projects(), 0)
		local frame = Instance.new("Frame")
		Projects(frame, {
			open = function() end,
			current = function()
				return nil, nil, false
			end,
			confirm = function() end,
			changed = function() end,
			manage = function() end,
		}).show()
		t.equal((frame:FindFirstChild("Message", true) :: TextLabel).Visible, true)
		t.equal((frame:FindFirstChild("filterProjects", true) :: TextBox).Visible, false)
		t.equal((frame:FindFirstChild("Location", true) :: TextLabel).Visible, false)
		frame:Destroy()
		copy:Destroy()
	end)
	root:Destroy()
	local passed, failures = t.finish()
	assert(#failures == 0, table.concat(failures, "\n"))
	return passed
end
