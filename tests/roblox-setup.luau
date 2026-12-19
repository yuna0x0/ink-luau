--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Run once in a fresh local tests/overwrite.project.json place, in Edit mode.
local History = game:GetService("ChangeHistoryService")
local server = game:GetService("ServerStorage")
local shared = game:GetService("ReplicatedStorage")
local kit = script.Parent.Kit
local Language = require(kit.core.Language)
local Libraries = require(kit.Libraries)
local Storage = require(kit.Storage)
local Setup = require(kit.PlaceSetup)
local SetupDialog = require(kit.SetupDialog)
local Links = require(kit.StoryLinks)
local Controls = require(kit.Controls)
local Project = require(kit.core.Project)
local ink = require(kit.InkRoblox.ink)
local Compatibility = require(kit.InkRoblox.ink.Compatibility)

local function checkImage(name: string)
	local source = kit:FindFirstChild("TourImages")
	local image = source and source:FindFirstChild(name)
	assert(image and image:IsA("StringValue"), name)
	local encoding = game:GetService("EncodingService")
	local base64 = string.gsub(image.Value, "%s", "")
	local bytes = encoding:Base64Decode(buffer.fromstring(base64))
	local algorithm = Enum.CompressionAlgorithm.Zstd
	assert(encoding:GetDecompressedBufferSize(bytes, algorithm) == 448 * 448 * 4, name)
	assert(buffer.len(encoding:DecompressBuffer(bytes, algorithm)) == 448 * 448 * 4, name)
end

local function checkWelcome()
	local unrelated = Instance.new("Folder")
	unrelated.Name, unrelated.Parent = "ink", server
	assert(Setup.canOffer())
	unrelated:SetAttribute("InkProject", true)
	assert(not Setup.canOffer())
	unrelated:Destroy()
	local orphan = Instance.new("Model")
	orphan.Name, orphan.Parent = "Renamed NPC", workspace
	orphan:SetAttribute("InkStarter", true)
	assert(not Setup.canOffer() and Setup.inspect({}).problem == "starterPartial")
	orphan:Destroy()
	local runtime = Libraries.create("ink")
	runtime.Name, runtime.Parent = "Renamed runtime", shared
	assert(Setup.canOffer())
	runtime:Destroy()
	local scripts = game:GetService("ServerScriptService")
	local debuggerOnly = Libraries.create("InkDebugger")
	debuggerOnly.Parent = scripts
	assert(Setup.canOffer())
	debuggerOnly:Destroy()

	-- Keep pre-existing objects in a separate undo step from starter installation.
	local fixture = assert(History:TryBeginRecording("WelcomeFixture"))
	local legacy = Instance.new("StringValue")
	legacy.Name, legacy.Parent = "ferry", server
	local handler = Instance.new("Script")
	handler.Enabled = false
	handler.Name, handler.Parent = "Server", scripts
	local library = Libraries.create("InkRoblox")
	library.Parent = shared
	assert(Setup.isFerry() and not Setup.canOffer())
	legacy:Destroy()
	handler:Destroy()
	assert(not Setup.isFerry() and Setup.canOffer())

	local original = Instance.new("Model")
	original.Name, original.Parent = "Noob", workspace
	History:FinishRecording(fixture, Enum.FinishRecordingOperation.Commit)
	assert(Setup.canOffer())
	local reusePlan = Setup.inspect(Libraries.scan())
	assert(not reusePlan.problem and reusePlan.library == library)
	local story, npc = Setup.apply(ink, reusePlan)
	assert(story and npc and npc ~= original and npc.Name == "Noob 2")
	assert(original.Parent == workspace and not original:GetAttribute("InkStarter"))
	assert(not Setup.canOffer())
	local canUndo, action = History:GetCanUndo()
	assert(canUndo and action == "InkSetup", tostring(action))
	History:Undo()
	task.wait()
	assert(not npc.Parent and original.Parent == workspace and library.Parent == shared)
	assert(Setup.canOffer())
	original:Destroy()
	library:Destroy()
	assert(Setup.canOffer())
end

-- Follow the welcome shortcut through place changes without a search per change.
local function checkOffer()
	local SetupOffer = require(kit.SetupOffer)
	local Selection = game:GetService("Selection")
	local scripts = game:GetService("ServerScriptService")
	local find, marks = Libraries.findProjectOrStarter, Libraries.isProjectOrStarter
	local searches, inspected = 0, 0
	Libraries.findProjectOrStarter = function()
		searches += 1
		return find()
	end
	Libraries.isProjectOrStarter = function(item)
		inspected += 1
		return marks(item)
	end
	local reports: { boolean } = {}
	local watch = SetupOffer.watch(function(offer)
		table.insert(reports, offer)
	end)
	local created: { Instance } = {}
	local function make(class: string, parent: Instance?, marker: string?): Instance
		local item = Instance.new(class)
		item.Name = "OfferTest"
		if marker then
			item:SetAttribute(marker, true)
		end
		item.Parent = parent
		table.insert(created, item)
		return item
	end
	-- One report and the given number of searches since the previous step.
	local function expect(label: string, offer: boolean?, searched: number)
		task.wait(0.3)
		assert(#reports == (if offer == nil then 0 else 1), label .. ": reports " .. #reports)
		assert(offer == nil or reports[1] == offer, label .. ": answer")
		assert(searches == searched, label .. ": searches " .. searches)
		assert(watch.start() == Setup.canOffer(), label .. ": rule")
		table.clear(reports)
		searches, inspected = 0, 0
	end

	assert(watch.start() and searches == 1)
	searches = 0
	expect("idle", nil, 0)
	local bulk = Instance.new("Folder")
	for _ = 1, 500 do
		Instance.new("Folder").Parent = bulk
	end
	bulk.Name, bulk.Parent = "OfferBulk", server
	table.insert(created, bulk)
	task.wait(0.3)
	assert(inspected == 501, "one check per added object: " .. inspected)
	expect("unrelated objects", nil, 0)

	local first = make("Folder", server, "InkProject")
	expect("first project", false, 0)
	local second = make("Model", workspace, "InkStarter")
	bulk:Clone().Parent = bulk
	task.wait(0.3)
	assert(inspected == 0, "nothing else is followed while one object answers: " .. inspected)
	expect("more objects", nil, 0)
	first.Parent = nil
	expect("another marker remains", nil, 1)
	second:SetAttribute("InkStarter", nil)
	expect("last marker removed", true, 1)
	second:SetAttribute("InkStarter", true)
	expect("earlier object marked again", false, 0)
	second:SetAttribute("InkStarter", nil)
	expect("unmarked again", true, 1)

	local chosen = make("Folder", server)
	Selection:Set({ chosen })
	task.wait()
	chosen:SetAttribute("InkProject", true)
	expect("selected object marked", false, 0)
	Selection:Set({})
	local parent = make("Folder", server)
	chosen.Parent = parent
	expect("moved marker", nil, 0)
	parent:SetAttribute("InkBackup", true)
	expect("backup hides its contents", true, 1)
	Selection:Set({ parent })
	task.wait()
	parent:SetAttribute("InkBackup", nil)
	expect("selected backup changed", false, 1)
	Selection:Set({})
	chosen.Parent = nil
	expect("marker removed", true, 1)

	-- A script can mark an existing object that is not selected. The next search finds it.
	local quiet = make("Folder", server)
	task.wait(0.3)
	quiet:SetAttribute("InkProject", true)
	task.wait(0.3)
	assert(#reports == 0 and watch.start() and not watch.check() and searches == 1)
	searches = 0
	quiet:SetAttribute("InkProject", nil)
	expect("checked object", true, 1)
	-- Keep the earlier steps out of the recording that Undo reverts.
	local fixture = assert(History:TryBeginRecording("OfferFixture"))
	local recorded = make("Folder", server)
	History:FinishRecording(fixture, Enum.FinishRecordingOperation.Commit)
	local recording = assert(History:TryBeginRecording("InkOfferTest"))
	recorded:SetAttribute("InkProject", true)
	History:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	expect("InkStudio recording", false, 1)
	History:Undo()
	expect("undo", true, 1)
	History:Redo()
	expect("redo", false, 0)
	recorded:SetAttribute("InkProject", nil)
	expect("unmarked", true, 1)

	local legacy = make("StringValue", server)
	local handler = make("Script", nil) :: Script
	handler.Enabled = false
	local library = make("Folder", shared)
	legacy.Name, handler.Name, library.Name = "ferry", "Server", "InkRoblox"
	handler.Parent = scripts
	expect("example", false, 0)
	legacy.Name = "ferry 2"
	expect("example renamed", true, 1)
	-- A rename that completes the example is found by the next search.
	legacy.Name = "ferry"
	task.wait(0.3)
	assert(#reports == 0 and watch.start() and not watch.check() and searches == 1)
	searches = 0
	handler.Parent = nil
	expect("example script removed", true, 0)
	legacy.Parent, library.Parent = nil, nil

	-- A pending update ends with the watch, and repeated use leaves one listener.
	make("Folder", server, "InkProject")
	watch.stop()
	task.wait(0.3)
	assert(#reports == 0 and searches == 0)
	for _, item in created do
		item.Parent = nil
	end
	inspected = 0
	make("Folder", server)
	task.wait(0.3)
	assert(inspected == 0, "stopped: " .. inspected)
	for _ = 1, 50 do
		assert(watch.start())
		watch.stop()
	end
	assert(watch.start() and searches == 51)
	inspected = 0
	make("Folder", server)
	task.wait(0.3)
	assert(inspected == 1, "listeners after 51 starts: " .. inspected)
	watch.stop()

	Libraries.findProjectOrStarter, Libraries.isProjectOrStarter = find, marks
	for _, item in created do
		item:Destroy()
	end
	assert(Setup.canOffer())
end

return function()
	assert(game.PlaceId == 0 and game:GetService("RunService"):IsEdit())
	assert(not server:FindFirstChild("InkStories") and #Libraries.scan() == 0)
	assert(Setup.canOffer())
	-- Exercise independent versions even on releases where all three numbers coincide.
	local fixture = kit:Clone()
	fixture:SetAttribute("InkVersion", "98.0.0")
	fixture.Starter:SetAttribute("InkTemplateVersion", "97.0.0")
	local bundled = fixture.InkRoblox:GetAttribute("InkVersion")
	local loadCopy = require
	local libraries: typeof(Libraries) = loadCopy(fixture.Libraries)
	local setup: typeof(Setup) = loadCopy(fixture.PlaceSetup)
	assert(libraries.latest == bundled)
	local installed = libraries.create("InkRoblox")
	installed.Parent = shared
	assert(setup.canOffer())
	local review = setup.inspect(libraries.scan())
	assert(not review.problem and review.library == installed and review.libraryVersion == bundled)
	assert(installed:GetAttribute("InkVersion") == bundled)
	installed:Destroy()
	fixture:Destroy()
	checkWelcome()
	checkOffer()
	checkImage("character")
	local count = 0
	for locale in Language.all do
		Language.use(locale)
		assert(Language.locale() == locale)
		local root = Instance.new("Frame")
		local dialog = SetupDialog(root, ink, function() end)
		assert(not dialog.visible())
		dialog.show()
		local accept = root:FindFirstChild("Accept", true) :: TextButton
		local cancel = root:FindFirstChild("Cancel", true) :: TextButton
		assert(accept.Interactable and accept.Text == Language.text("starterAction"))
		assert(cancel.Text == Language.text("cancel"))
		local hint = false
		for _, child in root:GetDescendants() do
			if child:IsA("TextLabel") and child.Text == Language.text("scriptHint") then
				hint = true
			end
		end
		assert(hint and string.find(Language.text("scriptHint"), "Script Injection", 1, true))
		assert(string.find(Language.text("scriptDenied"), "ink-luau", 1, true) ~= nil)
		assert(not string.find(Language.text("placeFailed"), "Script Injection", 1, true))
		root:Destroy()
		local debugger = Libraries.create("InkDebugger")
		local panel = assert(debugger:FindFirstChild("Panel"))
		for key in panel:GetAttributes() do
			assert(panel:GetAttribute(key) == Language.text(key), locale .. " " .. key)
		end
		debugger:Destroy()
		checkImage(locale .. "-story")
		checkImage(locale .. "-play")
		local files = { ["main.ink"] = Language.text("helloStory") }
		local output = Project.compile(ink, files, "main.ink")
		assert(output.json, locale)
		for choice = 1, 2 do
			local story = ink.Story.new(output.json)
			assert(story:ContinueMaximally() ~= "" and #story.currentChoices == 2, locale)
			story:ChooseChoiceIndex(choice)
			assert(story:ContinueMaximally() ~= "" and not story.canContinue, locale)
			story:ResetState()
			assert(story:ContinueMaximally() ~= "" and #story.currentChoices == 2)
		end
		count += 1
	end
	Language.use("en")
	assert(Compatibility.story(18) and Compatibility.story(21) and not Compatibility.story(22))
	assert(Compatibility.save(8) and Compatibility.save(10) and not Compatibility.save(11))
	local plan = Setup.inspect(Libraries.scan())
	assert(not plan.problem and plan.mode == "new")
	-- Preserve an unrelated recording and avoid suggesting a permission change.
	local held = assert(History:TryBeginRecording("BusyTest"))
	local _, _, busy = Setup.apply(ink, plan)
	local installedLibrary, libraryBusy = Libraries.install("InkRoblox")
	History:FinishRecording(held, Enum.FinishRecordingOperation.Cancel)
	assert(busy == "starterBusy" and not installedLibrary and libraryBusy == "starterBusy")
	assert(not server:FindFirstChild("InkStories") and #Libraries.scan() == 0)

	-- Fail after creating the story and the first library. Studio must roll both back.
	local create = Libraries.create
	local denied = 'Plugin "ink-luau" was denied script injection permission.'
	Libraries.create = function(kind: string): Instance
		if kind == "InkDebugger" then
			error(denied)
		end
		return create(kind)
	end
	local rejected, rejectedNpc, failureKey = Setup.apply(ink, plan)
	Libraries.create = create
	assert(not rejected and not rejectedNpc and failureKey == "scriptDenied", tostring(failureKey))
	assert(not server:FindFirstChild("InkStories") and #Libraries.scan() == 0)
	assert(not workspace:FindFirstChild("Noob") and not workspace:FindFirstChild("InkPlatform"))
	local function failedInstall(message: string, expected: string)
		Libraries.create = function(): Instance
			error(message)
		end
		local ok, failure = Libraries.install("ink")
		Libraries.create = create
		assert(not ok and failure == expected and not shared:FindFirstChild("ink"))
	end
	failedInstall(denied, "scriptDenied")
	failedInstall(denied .. " The user has been prompted for future attempts.", "scriptPrompt")
	failedInstall("Permission denied when opening a file", "placeFailed")

	local function blocked(key: string): Setup.Plan
		assert(Setup.canOffer())
		local current = Setup.inspect(Libraries.scan())
		assert(current.mode == "new" and current.problem == key, tostring(current.problem))
		assert(not Setup.apply(ink, current))
		assert(not server:FindFirstChild("InkStories"))
		return current
	end
	local fixtures =
		assert(kit:FindFirstChild("Release010"), "Run tools/lune/prepare-studio-tests first")
	local previous = assert(fixtures:FindFirstChild("InkRoblox")):Clone()
	previous.Parent = shared
	assert(blocked("starterVersion").installedVersion == "0.1.0")
	assert(not Setup.apply(ink, plan))
	for locale in Language.all do
		Language.use(locale)
		local root = Instance.new("Frame")
		local dialog = SetupDialog(root, ink, function() end)
		dialog.show()
		local button = root:FindFirstChild("Accept", true) :: TextButton
		local reason = root:FindFirstChild("Reason", true) :: TextLabel
		assert(button.Visible and button.Text == Language.text("starterAction"))
		assert(not button.Interactable and not button.Active and not button.Selectable)
		assert(
			string.find(reason.Text, "0.1.0", 1, true)
				and string.find(reason.Text, Libraries.latest, 1, true)
		)
		assert(string.find(reason.Text, Controls.projectPath("manageLibraries"), 1, true) ~= nil)
		assert(not root:FindFirstChild("Component", true))
		root:Destroy()
	end
	Language.use("en")
	previous:SetAttribute("InkExternal", true)
	blocked("starterExternal")
	previous:SetAttribute("InkExternal", nil)
	previous:SetAttribute("InkCustom", true)
	blocked("starterCustom")
	previous:Destroy()
	local current = Libraries.create("InkRoblox")
	current.Name, current.Parent = "Other", shared
	blocked("starterLocation")
	local extraCopy = current:Clone()
	extraCopy.Name, extraCopy.Parent = "InkRoblox", shared
	blocked("starterCopies")
	extraCopy:Destroy()
	current.Name = "InkRoblox"
	local reuse = Setup.inspect(Libraries.scan())
	assert(not reuse.problem and reuse.library == current)
	current:SetAttribute("InkVersion", "99.0.0")
	blocked("starterUnverified")
	current:SetAttribute("InkVersion", Libraries.latest)
	assert(current:FindFirstChild("Interaction")):Destroy()
	blocked("starterIncomplete")
	current:Destroy()
	local collision = Instance.new("Folder")
	collision.Name, collision.Parent = "InkRoblox", shared
	assert(blocked("starterOccupied").conflictAt == collision)
	collision.Name, collision.Parent = "Noob", workspace
	assert(blocked("starterOccupied").conflictAt == collision)
	collision.Name, collision.Parent = "InkRoblox", shared
	assert(not Setup.apply(ink, plan) and not server:FindFirstChild("InkStories"))
	collision:Destroy()
	local function occupied(custom: Script | LocalScript, parent: Instance)
		custom.Name = "InkDialogue"
		custom.Enabled = false
		custom.Source = "-- Game-owned dialogue"
		custom.Parent = parent
		assert(not Setup.existing())
		assert(blocked("starterOccupied").conflictAt == custom)
		assert(custom.Parent == parent and custom.Source == "-- Game-owned dialogue")
		assert(not custom:GetAttribute("InkStarter") and not custom:GetAttribute("InkStarterId"))
		custom:Destroy()
	end
	occupied(Instance.new("Script"), game:GetService("ServerScriptService"))
	occupied(
		Instance.new("LocalScript"),
		game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
	)
	local folder, model, reason = Setup.apply(ink, plan)
	assert(folder and model, reason or "Missing starter")
	assert(not Setup.apply(ink, plan))
	local revision = Storage.open(folder)
	assert(revision.json and revision.files[revision.main] == Language.text("helloStory"))
	local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
	assert(prompt and prompt.ActionText == Language.text("talk"))
	local handler = game:GetService("ServerScriptService"):FindFirstChild("InkDialogue")
	assert(handler and handler:IsA("Script") and handler.Enabled)
	assert(
		handler:GetAttribute("InkTemplateVersion") == kit.Starter:GetAttribute("InkTemplateVersion")
	)
	assert(Links.supported(handler), "Expected the managed starter to support story links")
	local root = assert(Storage.root())
	assert(root:GetAttribute("InkStoriesRoot") == true)
	root.Name = "物語 <&>"
	assert(Storage.locate(folder) == folder and Storage.unchanged(revision))
	local message = Instance.new("TextLabel")
	Controls.message(message, Language.text("saveProject"))
	assert(message.RichText and string.find(message.Text, "物語 &lt;&amp;&gt;", 1, true))
	message:Destroy()
	local otherRoot = Instance.new("Folder")
	otherRoot.Name, otherRoot.Parent = "InkStories", server
	assert(Setup.inspect({}).problem == "rootFolder" and Storage.validateName("Shop"))
	local surface = Instance.new("Frame")
	local dialog = SetupDialog(surface, ink, function() end)
	dialog.show()
	local issue = surface:FindFirstChild("Issue", true) :: TextLabel
	assert(
		issue.Text == Language.text("rootFolder")
			and not surface:FindFirstChild("LinkedStories", true)
	)
	otherRoot:Destroy()
	dialog.refresh({ projects = true })
	assert(surface:FindFirstChild("LinkedStories", true))
	local other = surface:FindFirstChild("Other", true) :: TextButton
	assert(other.Visible and other:GetAttribute("TextColor3") == "text")
	surface:Destroy()
	for _, removing in { false, true } do
		local frame = Instance.new("Frame")
		local actions = SetupDialog(frame, ink, function() end)
		actions.manage(handler, removing, function() end)
		local link = frame:FindFirstChild("Other", true) :: TextButton
		local confirm = frame:FindFirstChild("ConfirmRemoval", true) :: TextButton
		assert(confirm.Visible == removing and link.Visible ~= removing)
		assert(link:GetAttribute("TextColor3") == "text")
		assert(confirm:GetAttribute("BackgroundColor3") == "danger")
		frame:Destroy()
	end
	assert(Setup.inspect({}).story == folder)
	local extra = Storage.prepare("市場", revision.files, revision.main, revision.json)
	extra.Parent = folder.Parent
	assert(not Links.check(handler, extra, prompt), "Reused the first prompt")
	extra:SetAttribute("InkCompileFailed", true)
	assert(not Links.check(handler, extra, nil), "Linked an outdated build")
	extra:SetAttribute("InkCompileFailed", nil)
	local id = assert(Links.check(handler, extra, nil))
	assert(id == "市場" and not Links.add(handler, extra, nil, id), "Extra character")
	local binding = assert(Links.list(handler)[1])
	local target = binding.prompt
	assert(target and target:IsA("ProximityPrompt") and target:IsDescendantOf(workspace))
	local character = assert(target:FindFirstAncestorOfClass("Model"))
	extra.Name = "Shop"
	assert(Links.list(handler)[1].project == extra and Links.list(handler)[1].id == id)
	assert(not Links.check(handler, extra, nil), "Linked a project twice")
	local addition = Instance.new("Folder")
	addition.Parent = binding.source
	assert(Links.remove(handler, binding) and binding.source.Parent, "Removed custom content")
	addition:Destroy()
	assert(
		not Links.remove(handler, binding) and target.Parent and extra.Parent,
		"Unlink removed content"
	)
	assert(not Links.add(handler, extra, target, "Shop"), "Could not use an existing prompt")
	assert(not Links.remove(handler, Links.list(handler)[1]))
	extra.Name = "市場"
	assert(not Links.add(handler, extra, nil, id))
	local second = Links.list(handler)[1]
	local nextModel = assert(second.prompt and second.prompt:FindFirstAncestorOfClass("Model"))
	assert(nextModel:IsA("Model") and nextModel.Name ~= character.Name)
	assert(
		character:IsA("Model") and nextModel:GetPivot().Position ~= character:GetPivot().Position
	)
	assert(not Links.remove(handler, second))
	nextModel:Destroy()
	character:Destroy()
	extra:Destroy()
	root.Name = "InkStories"
	local debugger = assert(Setup.debugger(handler))
	assert(debugger.Parent == game:GetService("ServerScriptService"))
	assert(Libraries.debugMode(debugger) == "Off")
	local panel = debugger:FindFirstChild("Panel")
	assert(panel and panel:GetAttribute("debugState") == Language.text("debugState"))
	assert(not Libraries.setDebugMode(debugger, "Off", "Invalid"))
	assert(Libraries.setDebugMode(debugger, "Off", "View"))
	assert(not Libraries.setDebugMode(debugger, "Off", "Edit"))
	assert(
		Libraries.setDebugMode(debugger, "View", "Edit") and Libraries.debugMode(debugger) == "Edit"
	)
	assert(Libraries.setDebugMode(debugger, "Edit", "Off"))
	local source = handler.Source
	handler.Source = source .. "\n-- Additional prompts share this server.\n"
	local customized = handler.Source
	assert(not Links.supported(handler), "Custom starter treated as managed")
	local npc = handler:FindFirstChild("NPC") :: ObjectValue
	npc.Name = "FirstSpeaker"
	assert(Setup.inspect({}).mode == "existing" and not Setup.canOffer())
	assert(Libraries.setDebugMode(debugger, "Off", "View") and handler.Source == customized)
	assert(Libraries.setDebugMode(debugger, "View", "Off"))
	npc.Name, handler.Source = "NPC", source
	panel.Name = "DetachedPanel"
	assert(not Libraries.setDebugMode(debugger, "Off", "Edit"))
	panel.Name = "Panel"
	local external = Instance.new("Folder")
	external.Parent = debugger.Parent
	debugger.Parent = external
	for _, key in { "InkExternal", "InkCustom", "InkManaged" } do
		external:SetAttribute(key, key ~= "InkManaged")
		assert(not Libraries.setDebugMode(debugger, "Off", "Edit"))
		external:SetAttribute(key, nil)
	end
	debugger.Parent = external.Parent
	external:Destroy()
	local playerScripts = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	local client = playerScripts and playerScripts:FindFirstChild("InkDialogue")
	assert(client and client:IsA("LocalScript") and client.Enabled)
	assert(client:GetAttribute("DisableResetDuringDialogue") == false)
	assert(not Setup.canOffer())
	handler.Name, client.Name, model.Name = "SpeechServer", "SpeechClient", "案内人"
	folder.Name = "新しい物語.2 <&>"
	assert(not Libraries.needsInteraction(Libraries.scan()[1]))
	assert(Controls.location(folder) == "ServerStorage > InkStories > 新しい物語.2 <&>")
	assert(string.find(Controls.code(folder.Name), "&lt;&amp;&gt;", 1, true) ~= nil)
	local linked = Setup.inspect({})
	assert(
		linked.mode == "existing"
			and linked.npc == model
			and linked.story == folder
			and not linked.problem
	)
	local duplicate = handler:Clone()
	duplicate.Parent = handler.Parent
	assert(Setup.inspect({}).problem == "setupConflict")
	assert(Libraries.debugMode(debugger) == "Off")
	duplicate:Destroy()
	local torso = prompt.Parent
	prompt.Parent = nil
	assert(Setup.inspect({}).problem == "setupConflict")
	prompt.Parent = torso
	folder:SetAttribute("InkProject", nil)
	assert(Setup.inspect({}).problem == "setupConflict")
	folder:SetAttribute("InkProject", true)
	handler.Name, client.Name, model.Name = "InkDialogue", "InkDialogue", "Noob"
	folder.Name = "新しい物語"
	assert((handler:FindFirstChild("Project") :: ObjectValue).Value == folder)
	assert((handler:FindFirstChild("NPC") :: ObjectValue).Value == model)
	assert(Setup.inspect(Libraries.scan()).story == folder)
	folder.Name = "Hello"
	folder:SetAttribute("InkProjectVersion", 2)
	assert(not pcall(Storage.open, folder))
	assert(
		not pcall(Storage.save, revision.files, revision.main, revision.json, revision, nil, nil)
	)
	folder:SetAttribute("InkProjectVersion", nil)
	local old = Storage.open(folder)
	Storage.save(old.files, old.main, old.json, old, nil, nil)
	assert(folder:GetAttribute("InkProjectVersion") == 1)
	assert(#Libraries.scan() == 3 and #Storage.projects() == 1)
	return count
end
