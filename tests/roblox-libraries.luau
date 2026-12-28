--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- In the isolated overwrite test place in Edit mode:
-- require(game.ServerStorage.CheckLibraries)()
local History = game:GetService("ChangeHistoryService")
local shared = game:GetService("ReplicatedStorage")
local server = game:GetService("ServerStorage")
local harness = require(script.Parent.harness)
local kit = script.Parent.Kit
local Libraries = require(kit.Libraries)
local Changes = require(kit.LibraryChanges)
local Language = require(kit.core.Language)
local SetupDialog = require(kit.SetupDialog)
local PlaceHistory = require(kit.PlaceHistory)
local Theme = require(kit.Theme)
local latest, old = Libraries.latest, "0.1.0"

local function find(root: Instance): Libraries.Entry
	for _, entry in Libraries.scan() do
		if entry.root == root then
			return entry
		end
	end
	error("Library missing from scan")
end

local function released(kind: string, managed: boolean?): Instance
	local fixtures =
		assert(kit:FindFirstChild("Release010"), "Run tools/lune/prepare-studio-tests first")
	local model = assert(fixtures:FindFirstChild(kind)):Clone()
	if managed then
		for _, item in { model, model:FindFirstChild("ink") } do
			item:SetAttribute("InkManaged", true)
			item:SetAttribute("InkVersion", old)
			item:SetAttribute("InkLibrary", item.Name)
		end
	end
	return model
end

return function()
	assert(
		game.PlaceId == 0 and game:GetService("RunService"):IsEdit(),
		"Use a local place in Edit mode"
	)
	assert(
		not server:FindFirstChild("InkStories") and #Libraries.scan() == 0,
		"Use an empty test place"
	)
	assert(
		not shared:FindFirstChild("InkRoblox") and not shared:FindFirstChild("ink"),
		"Use an empty destination"
	)
	local t = harness.new()

	local function checkRow(
		kind: string,
		caption: string,
		role: string,
		action: string?,
		removable: boolean?
	)
		local root = Instance.new("Frame")
		local dialog = SetupDialog(root, require(kit.InkRoblox.ink), function() end)
		dialog.showLibraries()
		local status = root:FindFirstChild("LibraryStatus", true)
		assert(status and status:IsA("TextLabel"))
		local button = status.Parent and status.Parent:FindFirstChild(kind)
		t.equal(root:FindFirstChild("Remove" .. kind, true) ~= nil, removable == true)
		t.equal(status.Text, caption)
		t.equal(status.TextColor3, Theme.color(role))
		t.equal(status.TextWrapped, true)
		t.equal(if button and button:IsA("TextButton") then button.Text else nil, action)
		if kind == "InkRoblox" then
			local content = assert(status.Parent)
			local linked, runtime, editor = false, false, false
			for _, child in content:GetChildren() do
				if child:IsA("TextLabel") and child.Text == Language.text("updatesWith") then
					linked = true
					t.equal(child.TextColor3, Theme.color("text"))
				elseif child.Name == "Component" then
					local name = child:FindFirstChild("Library") :: TextLabel
					local version = child:FindFirstChild("Version") :: TextLabel
					if name.Text == "ink" then
						runtime = version.Text == latest
					elseif name.Text == "InkStudio" then
						editor = version.Text == kit:GetAttribute("InkVersion")
					end
				end
			end
			t.equal(linked, true)
			t.equal(runtime, true)
			t.equal(editor, true)
			t.equal(content:FindFirstChild("ink"), nil)
		end
		root:Destroy()
	end

	local function test(name: string, body: (Folder) -> ())
		t.test(name, function()
			local sandbox = Instance.new("Folder")
			sandbox.Name = "検査"
			sandbox.Parent = shared
			local ok, failure = pcall(body, sandbox)
			sandbox:Destroy()
			assert(ok, tostring(failure))
		end)
	end

	t.test(
		"the debugger installs separately, preserves configuration and protects edits",
		function()
			local scripts = game:GetService("ServerScriptService")
			local kind = "InkDebugger"
			local conflict = Instance.new("Folder")
			conflict.Name, conflict.Parent = kind, scripts
			t.equal(Libraries.install(kind), false)
			conflict:Destroy()
			t.equal(Libraries.install(kind), true)
			local root = assert(scripts:FindFirstChild(kind)) :: ModuleScript
			t.equal(shared:FindFirstChild(kind), nil)
			t.equal(shared:FindFirstChild("InkRoblox"), nil)
			t.equal(Libraries.install(kind), false)
			checkRow(
				kind,
				Language.text("managedBy", { manager = "InkStudio" }),
				"success",
				Language.text("settings"),
				true
			)
			t.equal(Libraries.setDebugMode(root, "Off", "View"), true)
			t.equal(Libraries.setDebugMode(root, "Off", "Edit"), false)
			root:SetAttribute("InkExternal", true)
			t.equal(Libraries.setDebugMode(root, "View", "Edit"), false)
			checkRow(kind, Language.text("externalLib"), "text", nil)
			root:SetAttribute("InkExternal", nil)
			local panel = assert(root:FindFirstChild("Panel")) :: LocalScript
			panel.Source ..= "\n-- Custom panel"
			local edited = find(root)
			t.equal(edited.state, "modified")
			t.equal(edited.repairable, true)
			t.equal(Libraries.setDebugMode(root, "View", "Edit"), false)
			panel.Source ..= "\n-- Later change"
			t.equal(Libraries.repair(edited), false)
			panel.Enabled = true
			t.equal(find(root).repairable, false)
			panel.Enabled = false
			local fixture = assert(History:TryBeginRecording("DebuggerChanges"))
			local ref = Instance.new("ObjectValue")
			ref.Value, ref.Parent = root, scripts
			root.Source ..= "\n-- Custom server"
			local oldSource = panel.Source
			local policy = assert(root:FindFirstChild("Policy"))
			History:FinishRecording(fixture, Enum.FinishRecordingOperation.Commit)
			t.equal(Libraries.repair(find(root)), true)
			local repaired = assert(scripts:FindFirstChild(kind))
			t.equal(ref.Value, repaired)
			t.equal(Libraries.debugMode(repaired), "View")
			t.equal(find(repaired).state, "managed")
			History:Undo()
			task.wait()
			t.equal(ref.Value, root)
			t.equal(root:FindFirstChild("Panel"), panel)
			t.equal(panel.Source, oldSource)
			t.equal(root:FindFirstChild("Policy"), policy)
			History:Redo()
			task.wait()
			t.equal(ref.Value, repaired)
			t.equal(repaired:FindFirstChild("Policy"), policy)
			t.equal(find(repaired).state, "managed")
			local backup = assert(server:FindFirstChild("InkDebugger_Backup"))
			t.equal(backup:GetAttribute("InkBackup"), true)
			backup:Destroy()
			ref:Destroy()
			repaired:SetAttribute("InkVersion", "99.0.0")
			t.equal(find(repaired).state, "incompatible")
			t.equal(Libraries.canUpdate(find(repaired)), false)
			repaired:Destroy()
		end
	)

	test("the status and available actions follow ownership changes", function(sandbox)
		local root = Libraries.create("InkRoblox")
		root.Parent = sandbox
		local entry = find(root)
		checkRow("InkRoblox", Language.text("managedBy", { manager = "InkStudio" }), "success", nil)
		root:SetAttribute("InkExternal", true)
		checkRow("InkRoblox", Language.text("externalLib"), "text", nil)
		t.equal(Libraries.update(entry), false)
		root:SetAttribute("InkExternal", nil)
		root:SetAttribute("InkCustom", true)
		checkRow("InkRoblox", Language.text("customLib"), "text", nil)
		local code = assert(root:FindFirstChild("Server")) :: ModuleScript
		code.Source ..= "\n-- local edit\n"
		checkRow("InkRoblox", Language.text("customLib"), "text", Language.text("repair"))
		assert(root:FindFirstChild("Client")):Destroy()
		checkRow("InkRoblox", Language.text("incompleteLib"), "warning", Language.text("repair"))
	end)

	t.test("removal belongs to the intact top-level installation", function()
		local manual = released("ink", false)
		manual.Parent = shared
		t.equal(Changes.canRemove(find(manual)), false)
		manual:Destroy()
		local root = released("InkRoblox", true)
		root.Parent = shared
		local child = assert(root:FindFirstChild("ink"))
		t.equal(Changes.canRemove(find(child)), false)
		local review = assert((Changes.review(find(root))))
		local clone = root:Clone()
		clone.Parent = shared
		t.equal(Changes.canRemove(find(root)), false)
		t.equal(Changes.remove(review), false)
		root.Parent = nil
		t.equal(Changes.remove(review), false)
		t.equal(clone.Parent, shared)
		clone:Destroy()
		root.Parent = shared
		root.Name = "Moved"
		t.equal(Changes.canRemove(find(root)), false)
		root.Name = "InkRoblox"
		child:AddTag("Custom")
		t.equal(Changes.canRemove(find(root)), false)
		child:RemoveTag("Custom")
		child:SetAttribute("Notes", "Keep")
		t.equal(Changes.canRemove(find(root)), false)
		child:SetAttribute("Notes", nil)
		local replacement = child:Clone()
		child.Parent = nil
		replacement.Parent = root
		t.equal(Changes.remove(review), false)
		t.equal(Changes.remove(assert((Changes.review(find(root))))), true)
		t.equal(root.Parent, nil)
		root:Destroy()
		child:Destroy()
	end)

	t.test("removal rechecks references and leaves separate installations alone", function()
		assert(Libraries.install("InkRoblox"))
		assert(Libraries.install("ink"))
		local root = assert(shared:FindFirstChild("InkRoblox"))
		local runtime = assert(shared:FindFirstChild("ink"))
		local review = assert((Changes.review(find(root))))
		local ref = Instance.new("ObjectValue")
		ref.Value, ref.Parent = assert(root:FindFirstChild("ink")), server
		local current, reason, blocker = Changes.review(find(root))
		t.equal(current, nil)
		t.equal(reason, "libraryReferenced")
		t.equal(blocker, ref)
		t.equal(Changes.remove(review), false)
		ref:Destroy()
		local blocked = Instance.new("Folder")
		blocked:SetAttribute("InkFerry", true)
		blocked.Parent = server
		t.equal(Changes.remove(review), false)
		blocked:Destroy()
		local busy = assert(History:TryBeginRecording("BusyRemoval"))
		local ok, failure = Changes.remove(review)
		History:FinishRecording(busy, Enum.FinishRecordingOperation.Cancel)
		t.equal(ok, false)
		t.equal(failure, "starterBusy")
		assert(Changes.remove(assert((Changes.review(find(root))))))
		t.equal(root.Parent, nil)
		t.equal(runtime.Parent, shared)
		History:Undo()
		task.wait()
		t.equal(root.Parent, shared)
		History:Redo()
		task.wait()
		t.equal(root.Parent, nil)
		t.equal(runtime.Parent, shared)
		runtime:Destroy()
	end)

	t.test("the open list follows tags, edits and moves without offering manual copies", function()
		local root = Libraries.create("InkRoblox")
		root.Parent = shared
		local module = assert(root:FindFirstChild("Server")) :: ModuleScript
		local source = module.Source
		local widget = Instance.new("ScreenGui")
		local frame = Instance.new("Frame")
		frame.Parent = widget
		local dialog: any
		local stop, changed = PlaceHistory.watch(widget, function(changes)
			dialog.refresh(changes)
		end)
		dialog = SetupDialog(frame, require(kit.InkRoblox.ink), function() end, changed)
		dialog.showLibraries()
		local function expect(visible: boolean)
			local deadline = os.clock() + 1
			while (frame:FindFirstChild("RemoveInkRoblox", true) ~= nil) ~= visible do
				assert(os.clock() < deadline, "Removal visibility did not follow the library")
				task.wait()
			end
			t.equal(frame:FindFirstChild("Removeink", true), nil)
		end
		expect(true)
		module:AddTag("Keep")
		expect(false)
		module:RemoveTag("Keep")
		expect(true)
		module.Source ..= "\n-- changed"
		expect(false)
		module.Source = source
		expect(true)
		root.Parent = server
		expect(false)
		root.Parent = shared
		expect(true)
		root:SetAttribute("InkManaged", nil)
		assert(root:FindFirstChild("ink")):SetAttribute("InkManaged", nil)
		expect(false)
		stop()
		widget:Destroy()
		root:Destroy()
	end)

	t.test("fresh installs only use the bundled build", function()
		t.equal(Libraries.install("InkRoblox"), true)
		local root = assert(shared:FindFirstChild("InkRoblox"))
		t.equal(#Libraries.scan(), 2)
		t.equal(find(root).version, latest)
		t.equal(Libraries.install("InkRoblox"), false)
		t.equal(Libraries.canUpdate(find(root)), false)
		t.equal(Libraries.update(find(root)), false)
		root:Destroy()
	end)

	t.test(
		"a verified older integration updates with its runtime without breaking references",
		function()
			local root = released("InkRoblox", true)
			local serverScript = assert(root:FindFirstChild("Server"))
			local runtime = assert(root:FindFirstChild("ink"))
			local originalStory = assert(runtime:FindFirstChild("Story"))
			serverScript:SetAttribute("Example", "Preserved")
			local link = Instance.new("ObjectValue")
			link.Value = serverScript
			link.Parent = shared
			root.Parent = shared
			local before = find(root)
			t.equal(before.version, old)
			t.equal(Libraries.canUpdate(before), true)
			t.equal(Libraries.update(find(runtime)), false)
			local handler = Instance.new("Script")
			handler.Source =
				"local interaction = require(game.ReplicatedStorage.InkRoblox.Interaction)"
			handler.Parent = game:GetService("ServerScriptService")
			t.equal(Libraries.needsInteraction(before), true)
			t.equal(Libraries.update(before), true)
			t.equal(Libraries.update(before), false)
			t.equal(find(root).version, latest)
			t.equal(find(root).state, "managed")
			local current = assert(root:FindFirstChild("ink"))
			t.equal(find(current).version, latest)
			t.equal(current:FindFirstChild("Story"), originalStory)
			t.equal(link.Value, root:FindFirstChild("Server"))
			t.equal(assert(link.Value):GetAttribute("Example"), "Preserved")
			link:Destroy()
			t.equal(Libraries.needsInteraction(find(root)), false)
			handler:Destroy()
			root:Destroy()
		end
	)

	test("a matching manual runtime needs explicit adoption", function(sandbox)
		local root = released("ink")
		root.Name = "物語"
		root.Parent = sandbox
		local entry = find(root)
		t.equal(entry.state, "unmanaged")
		t.equal(entry.version, old)
		t.equal(Libraries.update(entry), false)
		t.equal(Libraries.update(entry, true), true)
		local installed = assert(sandbox:FindFirstChild("物語"))
		t.equal(find(installed).state, "managed")
		t.equal(find(installed).version, latest)
		t.equal(Libraries.canUpdate(find(installed)), false)
	end)

	-- Both earlier releases have the tree of the bundled build under another label.
	for _, same in { "0.2.0", "0.2.1" } do
		local function relabelled(kind: string, managed: boolean): Instance
			local model = Libraries.create(kind)
			for _, item in { model, model:FindFirstChild("ink") } do
				item:SetAttribute("InkVersion", same)
				if not managed then
					item:SetAttribute("InkManaged", nil)
				end
			end
			return model
		end

		t.test(same .. " updates its label and keeps its modules", function()
			local root = relabelled("InkRoblox", true)
			local serverScript = assert(root:FindFirstChild("Server"))
			local runtime = assert(root:FindFirstChild("ink"))
			local fixture = assert(History:TryBeginRecording("OlderLibrary"))
			local link = Instance.new("ObjectValue")
			link.Value = serverScript
			link.Parent = shared
			root.Parent = shared
			History:FinishRecording(fixture, Enum.FinishRecordingOperation.Commit)
			local before = find(root)
			t.equal(before.version, same)
			t.equal(before.state, "managed")
			t.equal(before.repairable, false)
			t.equal(Libraries.canUpdate(before), true)
			t.equal(find(runtime).version, same)
			t.equal(Libraries.canUpdate(find(runtime)), false)
			t.equal(Libraries.update(before), true)
			t.equal(Libraries.update(before), false)
			checkRow(
				"InkRoblox",
				Language.text("managedBy", { manager = "InkStudio" }),
				"success",
				nil,
				true
			)
			t.equal(shared:FindFirstChild("InkRoblox"), root)
			t.equal(root:FindFirstChild("Server"), serverScript)
			t.equal(root:FindFirstChild("ink"), runtime)
			t.equal(link.Value, serverScript)
			t.equal(find(root).version, latest)
			t.equal(find(root).state, "managed")
			t.equal(find(runtime).version, latest)
			t.equal(Libraries.canUpdate(find(root)), false)
			History:Undo()
			task.wait()
			t.equal(find(root).version, same)
			t.equal(Libraries.canUpdate(find(root)), true)
			History:Redo()
			task.wait()
			t.equal(find(root).version, latest)
			link:Destroy()
			root:Destroy()
		end)

		test(same .. " needs adoption when installed by hand", function(sandbox)
			local root = relabelled("ink", false)
			root.Parent = sandbox
			local entry = find(root)
			t.equal(entry.state, "unmanaged")
			t.equal(entry.version, same)
			t.equal(Libraries.update(entry), false)
			t.equal(Libraries.update(entry, true), true)
			t.equal(find(root).state, "managed")
			t.equal(find(root).version, latest)
			local edited = relabelled("ink", true)
			edited.Name, edited.Parent = "Edited", sandbox
			local story = assert(edited:FindFirstChild("Story")) :: ModuleScript
			story.Source ..= "\n-- local edit"
			local changed = find(edited)
			t.equal(changed.state, "modified")
			t.equal(Libraries.canUpdate(changed), false)
			t.equal(Libraries.update(changed), false)
			t.equal(edited:GetAttribute("InkVersion"), same)
		end)

		t.test(same .. " debugger keeps its mode in an update", function()
			local scripts = game:GetService("ServerScriptService")
			t.equal(Libraries.install("InkDebugger"), true)
			local root = assert(scripts:FindFirstChild("InkDebugger"))
			t.equal(Libraries.setDebugMode(root, "Off", "View"), true)
			local label = assert(History:TryBeginRecording("OlderDebugger"))
			root:SetAttribute("InkVersion", same)
			History:FinishRecording(label, Enum.FinishRecordingOperation.Commit)
			local entry = find(root)
			t.equal(entry.version, same)
			t.equal(entry.state, "managed")
			t.equal(Libraries.debugMode(root), nil)
			t.equal(Libraries.canUpdate(entry), true)
			t.equal(Libraries.update(entry), true)
			t.equal(scripts:FindFirstChild("InkDebugger"), root)
			t.equal(find(root).version, latest)
			t.equal(Libraries.debugMode(root), "View")
			root:Destroy()
		end)
	end

	test("edited sources, added children and future metadata remain unchanged", function(sandbox)
		local root = Libraries.create("InkRoblox")
		root.Parent = sandbox
		local before = find(root)
		local extra = Instance.new("StringValue")
		extra.Parent = root
		t.equal(Libraries.update(before), false)
		extra:Destroy()
		root:SetAttribute("InkVersion", "3.0.0")
		t.equal(Libraries.update(find(root), true), false)
		t.equal(root:GetAttribute("InkVersion"), "3.0.0")
		root:SetAttribute("InkVersion", latest)
		local code = assert(root:FindFirstChild("Interaction")) :: ModuleScript
		local edited = code.Source .. "\n-- local edits\n"
		code.Source = edited
		t.equal(find(root).state, "modified")
		t.equal(Libraries.update(before), false)
		t.equal(code.Source, edited)
	end)

	test("an external reference prevents adoption without changing either copy", function(sandbox)
		local root = released("ink")
		root.Parent = sandbox
		local link = Instance.new("ObjectValue")
		link:SetAttribute("InkExternal", true)
		link.Value = root
		link.Parent = sandbox
		t.equal(Libraries.update(find(root), true), false)
		t.equal(sandbox:FindFirstChild("ink"), root)
		t.equal(link.Value, root)
		t.equal(find(root).version, old)
	end)

	test("duplicates and moved installations invalidate confirmation", function(sandbox)
		local root = released("ink", true)
		root.Parent = sandbox
		local before = find(root)
		local duplicate = root:Clone()
		duplicate.Parent = sandbox
		t.equal(Libraries.update(before), false)
		duplicate:Destroy()
		sandbox:SetAttribute("InkLibrary", "InkStudio")
		t.equal(#Libraries.scan(), 0)
		t.equal(Libraries.update(before), false)
		sandbox:SetAttribute("InkLibrary", nil)
		root.Name = "Moved"
		t.equal(Libraries.update(before), false)
	end)

	test(
		"missing runtime code, nested external copies and extra modules block updates",
		function(sandbox)
			local root = released("InkRoblox", true)
			local runtime = assert(root:FindFirstChild("ink"))
			root.Parent = sandbox
			local addition = Instance.new("ModuleScript")
			addition.Name, addition.Parent = "Interaction", root
			t.equal(Libraries.update(find(root)), false)
			addition:Destroy()
			runtime:SetAttribute("InkExternal", true)
			t.equal(find(root).state, "external")
			t.equal(Libraries.update(find(root), true), false)
			runtime:SetAttribute("InkExternal", nil)
			assert(runtime:FindFirstChild("Story")):Destroy()
			t.equal(Libraries.update(find(root), true), false)
		end
	)

	test("custom edits are protected and repair is opt-in with a backup", function(sandbox)
		local root = Libraries.create("InkRoblox")
		root.Name = "TestDialogue"
		root.Parent = sandbox
		local code = root:FindFirstChild("Server") :: ModuleScript
		local original = code.Source
		code.Source ..= "\n-- changed\n"
		root:SetAttribute("InkCustom", true)
		local first = find(root)
		t.equal(first.state, "custom")
		t.equal(Libraries.update(first, true), false)
		code.Source ..= "\n-- newer edit"
		t.equal(Libraries.repair(first), false)
		local edited = code.Source
		assert(root:FindFirstChild("Client")):Destroy()
		local damaged = find(root)
		t.equal(damaged.state, "incomplete")
		t.equal(Libraries.repair(damaged), true)
		local backup = assert(server:FindFirstChild("TestDialogue_Backup"))
		t.equal(backup:GetAttribute("InkBackup"), true)
		t.equal((backup:FindFirstChild("Server") :: ModuleScript).Source, edited)
		t.equal(#Libraries.scan(), 2)
		t.equal((assert(root:FindFirstChild("Server")) :: ModuleScript).Source, original)
		t.equal(code.Source, edited)
		t.equal(find(root).state, "managed")
		backup:Destroy()
	end)

	test("external and unknown versions refuse repair", function(sandbox)
		local root = Libraries.create("ink")
		root.Parent = sandbox
		assert(root:IsA("ModuleScript"))
		root.Source = ""
		local before = find(root)
		t.equal(before.state, "incomplete")
		root:SetAttribute("InkExternal", true)
		t.equal(Libraries.repair(before), false)
		t.equal(Libraries.repair(find(root)), false)
		root:SetAttribute("InkExternal", nil)
		root:SetAttribute("InkVersion", "3.0.0")
		t.equal(find(root).state, "incompatible")
		t.equal(Libraries.repair(find(root)), false)
	end)

	local packages: { [string]: { string } } = {
		Wally = { "_Index", "yuna0x0_ink@0.1.0", "ink" },
		pesde = { ".pesde", "yuna0x0+ink", old, "ink", "src" },
		["npm / roblox-ts"] = { "rbxts_include", "node_modules", "@rbxts", "ink", "src" },
		npm = { "@rbxts", "ink", "src" },
	}
	local function checkPackage(manager: string, path: { string })
		test("external " .. manager .. " package stays read-only in " .. path[1], function(sandbox)
			local parent = sandbox
			for i = 1, #path - 1 do
				local folder = Instance.new("Folder")
				folder.Name, folder.Parent = path[i], parent
				parent = folder
			end
			local root = released("ink")
			if manager ~= "Wally" then
				assert(root:FindFirstChild("LICENSE")):Destroy()
			end
			root.Name, root.Parent = path[#path], parent
			local entry = find(root)
			checkRow("ink", Language.text("managedBy", { manager = manager }), "text", nil)
			t.equal(entry.manager, manager)
			t.equal(entry.state, "external")
			t.equal(entry.version, old)
			t.equal(Libraries.update(entry, true), false)
			t.equal(Libraries.install("ink"), false)
			t.equal(root:GetAttribute("InkVersion"), nil)
		end)
	end
	for manager, path in packages do
		checkPackage(manager, path)
	end
	checkPackage("npm", { "@yuna0x0", "ink-luau", "src" })

	test("old metadata alone never proves a release or allows a repair", function(sandbox)
		local root = released("InkRoblox", true)
		root.Parent = sandbox
		local entry = find(root)
		root:SetAttribute("InkCustom", true)
		t.equal(Libraries.canUpdate(find(root)), false)
		t.equal(Libraries.update(entry), false)
		root:SetAttribute("InkCustom", nil)
		local source = assert(root:FindFirstChild("Server")) :: ModuleScript
		source.Source ..= "\n-- modified"
		local changed = find(root)
		t.equal(Libraries.update(entry), false)
		t.equal(Libraries.canUpdate(changed), false)
		t.equal(Libraries.repair(changed), false)
		t.equal(changed.version, old)
		t.equal(changed.state, "modified")
		root:SetAttribute("InkCustom", true)
		t.equal(find(root).state, "custom")
	end)

	test(
		"a future release stays visible and read-only even with valid ownership markers",
		function(sandbox)
			local root = released("InkRoblox", true)
			root.Parent = sandbox
			local offered = find(root)
			root:SetAttribute("InkVersion", "9.0.0")
			local future = find(root)
			t.equal(future.version, "9.0.0")
			t.equal(future.state, "incompatible")
			t.equal(Libraries.canUpdate(future), false)
			t.equal(Libraries.update(offered), false)
			t.equal(Libraries.repair(future), false)
			local adapter = Libraries.create("InkRoblox")
			adapter.Name, adapter.Parent = "Second", sandbox
			local runtime = assert(adapter:FindFirstChild("ink")) :: ModuleScript
			runtime:SetAttribute("InkVersion", "9.0.0")
			runtime.Source ..= "\n-- future code"
			t.equal(Libraries.repair(find(adapter)), false)
			t.equal(runtime:GetAttribute("InkVersion"), "9.0.0")
		end
	)
	t.test("Undo and Redo keep script text, version, references and backup together", function()
		local widget = Instance.new("ScreenGui")
		local frame = Instance.new("Frame")
		frame.Parent = widget
		local dialog = SetupDialog(frame, require(kit.InkRoblox.ink), function() end)
		local updates = 0
		local disconnect = PlaceHistory.watch(widget, function(changes)
			dialog.refresh(changes)
			updates += 1
		end)
		local function updated()
			local before, deadline = updates, os.clock() + 2
			repeat
				task.wait()
			until updates > before or os.clock() > deadline
			assert(updates == before + 1, "Missing live refresh")
		end
		local function checkLive(action: string?, state: string)
			assert(dialog.visible())
			local label = frame:FindFirstChild("LibraryStatus", true) :: TextLabel
			local button = assert(label.Parent):FindFirstChild("InkRoblox") :: TextButton?
			t.equal(label.Text, state)
			t.equal(if button then button.Text else nil, action)
		end
		local function undo()
			local ok, name = History:GetCanUndo()
			assert(ok and name == "InkLibraries", tostring(name))
			History:Undo()
			updated()
		end
		local function redo()
			local ok, name = History:GetCanRedo()
			assert(ok and name == "InkLibraries", tostring(name))
			History:Redo()
			updated()
		end
		local fixture = assert(History:TryBeginRecording("TestReleasedLibrary"))
		local root = released("InkRoblox", true)
		root.Name = "HistoryTest"
		root.Parent = shared
		local original = assert(root:FindFirstChild("Server")) :: ModuleScript
		local oldText = original.Source
		local link = Instance.new("ObjectValue")
		link.Value = original
		link.Parent = shared
		History:FinishRecording(fixture, Enum.FinishRecordingOperation.Commit)
		assert(Libraries.update(find(root)))
		t.equal(find(root).state, "managed")
		dialog.showLibraries()
		local managed = Language.text("managedBy", { manager = "InkStudio" })
		checkLive(nil, managed)
		undo()
		checkLive(Language.text("update"), managed)
		t.equal(link.Value, original)
		t.equal(root:FindFirstChild("Server"), original)
		t.equal(original.Source, oldText)
		t.equal(find(root).version, old)
		t.equal(Libraries.canUpdate(find(root)), true)
		redo()
		checkLive(nil, managed)
		t.equal(find(root).state, "managed")
		t.equal(find(root).version, latest)
		local current = assert(root:FindFirstChild("Server")) :: ModuleScript
		t.equal(link.Value, current)
		local edits = assert(History:TryBeginRecording("TestCustomLibrary"))
		current.Source ..= "\n-- custom\n"
		root:SetAttribute("InkCustom", true)
		History:FinishRecording(edits, Enum.FinishRecordingOperation.Commit)
		local changed = current.Source
		assert(Libraries.repair(find(root)))
		undo()
		checkLive(Language.text("repair"), Language.text("customLib"))
		t.equal(link.Value, current)
		t.equal(current.Source, changed)
		t.equal(find(root).state, "custom")
		t.equal(server:FindFirstChild("HistoryTest_Backup"), nil)
		redo()
		checkLive(nil, managed)
		t.equal(find(root).state, "managed")
		t.equal(link.Value, root:FindFirstChild("Server"))
		local backup = assert(server:FindFirstChild("HistoryTest_Backup"))
		t.equal((assert(backup:FindFirstChild("Server")) :: ModuleScript).Source, changed)
		disconnect()
		widget:Destroy()
		backup:Destroy()
		root:Destroy()
		link:Destroy()
	end)
	local passed, failures = t.finish()
	assert(#failures == 0, table.concat(failures, "\n"))
	return passed
end
