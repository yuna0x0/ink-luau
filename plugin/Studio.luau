--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local Navigation = require(script.Parent.core.Navigation)
local Editor = require(script.Parent.core.Editor)
local Language = require(script.Parent.core.Language)
local Tabs = require(script.Parent.core.Tabs)
local Project = require(script.Parent.core.Project)
local Preview = require(script.Parent.core.Preview)
local Storage = require(script.Parent.Storage)
local Theme = require(script.Parent.Theme)
local UI = require(script.Parent.UI)
local Controls = require(script.Parent.Controls)
local Explorer = require(script.Parent.Explorer)
local Recovery = require(script.Parent.Recovery)
local ProjectDialog = require(script.Parent.ProjectDialog)
local SetupDialog = require(script.Parent.SetupDialog)
local SetupOffer = require(script.Parent.SetupOffer)
local PlaceHistory = require(script.Parent.PlaceHistory)
local ProjectWatch = require(script.Parent.ProjectWatch)
local SaveDialog = require(script.Parent.SaveDialog)
local ImportDialog = require(script.Parent.ImportDialog)
local Projects = require(script.Parent.Projects)
local Preferences = require(script.Parent.Preferences)
local Drafts = require(script.Parent.Drafts)
local CodeView = require(script.Parent.CodeView)
local Logo = require(script.Parent.Logo)
local PlayView = require(script.Parent.PlayView)

local px = UDim2.fromOffset

return function(widget: DockWidgetPluginGui, ink: any, settings: Plugin)
	local root = UI.frame(widget, "Workspace", px(0, 0), UDim2.fromScale(1, 1), "line")
	local originalTitle = widget.Title
	local sizes = Preferences.read(settings)
	UI.setSize(root, sizes.ui)
	local bar = UI.frame(root, "Toolbar", px(0, 0), UDim2.new(1, 0, 0, 49), "canvas")
	local brand = UI.make("ImageLabel", bar, {
		Name = "Brand",
		Position = px(16, 9),
		Size = px(32, 32),
	})
	local logo = Logo.get()
	if logo then
		brand.ImageContent = logo
	else
		UI.text(bar, "Name", "ink", px(16, 0), px(43, 48), "text", Enum.Font.BuilderSansBold, 23)
	end
	local divider = UI.frame(bar, "Divider", px(63, 12), px(1, 25), "line")
	local actions = UI.row(bar, "Actions", px(72, 0), UDim2.new(1, -86, 1, 0))
	local function fitToolbar()
		local compact = root.AbsoluteSize.X < 760
		brand.Visible = not compact
		local name = bar:FindFirstChild("Name")
		if name and name:IsA("TextLabel") then
			name.Visible = not compact
		end
		divider.Visible = not compact
		local inset = if compact then 8 else 72
		actions.Position = px(inset, 0)
		actions.Size = UDim2.new(1, -inset - 10, 1, 0)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitToolbar)
	fitToolbar()
	local popup = Controls.menu(root)
	local projects = UI.fit(actions, "Project", Language.text("project"), 32, "flat")
	local edit = UI.fit(actions, "Edit", Language.text("edit"), 32, "flat")
	local search = Controls.button(root, actions, "find", px(0, 0), 32)
	local saved = UI.text(actions, "Saved", "", px(0, 0), UDim2.fromScale(0, 1), "muted", nil, 16)
	saved.TextXAlignment = Enum.TextXAlignment.Right
	saved.TextWrapped = true
	UI.make("UIPadding", saved, { PaddingRight = UDim.new(0, 10) })
	UI.fill(saved)
	local draftsButton = UI.fit(actions, "Drafts", Language.text("drafts"), 32)
	draftsButton.Visible = false
	local save = UI.fit(actions, "Save", Language.text("save"), 32, "primary")
	Controls.truncated(root, saved, saved)
	local gear = Controls.button(root, actions, "settings", px(0, 0), 32)
	local left = UI.frame(root, "SourcePanel", px(0, 50), UDim2.new(0.58, -1, 1, -85), "canvas")
	local right =
		UI.frame(root, "Preview", UDim2.new(0.58, 0, 0, 50), UDim2.new(0.42, 0, 1, -85), "panel")
	local area = UI.frame(left, "Page", px(0, 40), UDim2.new(1, 0, 1, -40), "canvas")
	area.ClipsDescendants = true
	local footer =
		UI.frame(root, "Footer", UDim2.new(0, 0, 1, -34), UDim2.new(1, 0, 0, 34), "footer")
	local footerRow = UI.row(footer, "Row", px(10, 0), UDim2.new(1, -20, 1, 0), 8)
	local toggleFiles = Controls.button(root, footerRow, "files", px(0, 0), 26)
	local status =
		UI.text(footerRow, "Status", "", px(0, 0), UDim2.fromScale(0, 1), "muted", nil, 16)
	UI.fill(status)
	Controls.truncated(root, status, status)
	local diagnostic = UI.button(footerRow, "Diagnostic", "", px(0, 0), px(0, 26), "flat")
	UI.fill(diagnostic)
	for _, message in { status, diagnostic } do
		UI.make(
			"UIPadding",
			message,
			{ PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }
		)
	end
	diagnostic.TextXAlignment = Enum.TextXAlignment.Left
	diagnostic.TextTruncate = Enum.TextTruncate.AtEnd
	local hint =
		UI.text(root, "DiagnosticHint", "", UDim2.new(0, 12, 1, -40), UDim2.new(1, -24, 0, 0))
	hint.AnchorPoint = Vector2.new(0, 1)
	hint.TextTruncate = Enum.TextTruncate.None
	hint.TextWrapped = true
	hint.AutomaticSize = Enum.AutomaticSize.Y
	hint.ZIndex = 14
	hint.BackgroundTransparency = 0
	UI.paint(hint, "BackgroundColor3", "button")
	UI.make("UIPadding", hint, {
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
		PaddingTop = UDim.new(0, 7),
		PaddingBottom = UDim.new(0, 7),
	})
	hint.Visible = false
	UI.hover(diagnostic, function(over)
		hint.Text = diagnostic.Text
		hint.Visible = over and not diagnostic.TextFits
	end)
	local position =
		UI.text(footerRow, "Position", "", px(0, 0), UDim2.fromScale(0, 1), "muted", nil, 15)
	position.AutomaticSize = Enum.AutomaticSize.X
	position.TextTruncate = Enum.TextTruncate.None
	local togglePreview = Controls.button(root, footerRow, "preview", px(0, 0), 26)

	local files: Project.Files = {}
	local baseline: Project.Files = {}
	local function changed(name: string): boolean
		return files[name] ~= baseline[name]
	end
	local docs: { [string]: Editor.Document } = {}
	local main, active = "", ""
	local project: Storage.Revision? = nil
	local detached: Storage.Revision? = nil
	local opened: Project.Snapshot? = nil
	local openedRename: string? = nil
	local keepDraft = false
	-- A detached project can still return to its last known saved copy.
	-- Never resolve a discard by looking up a folder with the same name.
	local function checkpoint(): Project.Snapshot?
		return project or detached or opened
	end
	local localNames: { [string]: string } = {}
	local dirty = false
	local saving = false
	local dialog = ProjectDialog(root)
	local sourceName: string? = nil
	local renamedFrom: string? = nil
	local function projectTitle(): string
		return Project.title(sourceName)
	end
	local result: Project.Result? = nil
	local revision = 0
	local alive = true
	local currentDiagnostic = 0
	local jumped = false
	local function notify(message: string, role: string?, jump: boolean?, rich: boolean?)
		hint.Visible = false
		footer.Visible = main ~= "" or message ~= ""
		toggleFiles.Visible, togglePreview.Visible = main ~= "", main ~= ""
		status.Visible, diagnostic.Visible = not jump, jump == true
		local target = if jump then diagnostic else status
		if rich then
			target.RichText = true
			target.Text = message
		else
			Controls.message(target, message)
		end
		UI.paint(target, "TextColor3", role or "muted")
	end
	-- Keep the same recovery scope and explanation throughout this editor session.
	local placeId = game.PlaceId
	local recovery = Recovery(
		settings,
		tostring(game:GetService("StudioService"):GetUserId()) .. "_" .. tostring(placeId)
	)
	local pendingBackup = false
	local backupFailed = false
	local lastBackup = -math.huge
	local function checked(op: () -> ())
		local ok, err = pcall(op)
		backupFailed = not ok
		if not ok then
			saved.Text =
				Language.text(if err == "InkDraftsFull" then "draftsFull" else "backupFailed")
			UI.paint(saved, "TextColor3", "error")
			warn("ink: " .. tostring(err))
		else
			UI.paint(saved, "TextColor3", "muted")
		end
	end
	local function flush()
		if not dirty or not pendingBackup then
			return
		end
		lastBackup = os.clock()
		checked(function()
			recovery.write(files, main, active, sourceName, baseline, renamedFrom)
		end)
		pendingBackup = backupFailed
		if not backupFailed then
			saved.Text = Language.text(if project then "unsaved" else "notSaved")
			UI.paint(saved, "TextColor3", "warning")
		end
	end
	-- A build that another tool stored, or that a file sync left in place, can
	-- be older than the stored files. Saving the project writes the current one.
	local function staleBuild(): boolean
		return project ~= nil
			and not project.failed
			and result ~= nil
			and result.json ~= project.json
	end
	local pendingBuild: Storage.Revision? = nil
	local lastBuild = -math.huge
	local function savedStatus()
		if not project then
			return if main == "" then "" else Language.text("notSaved")
		end
		if project.failed then
			return Language.text(if project.json then "oldBuild" else "noBuild")
		end
		if staleBuild() then
			return Language.text("oldBuild")
		end
		return Language.text("saved", { name = project.folder.Name })
	end
	local explorer: any
	local function setProjectName(name: string?, original: string?)
		sourceName = name
		renamedFrom = original
		explorer.title(projectTitle(), renamedFrom ~= nil)
		local title = if main == ""
			then originalTitle
			else projectTitle() .. " (" .. originalTitle .. ")"
		if widget.Title ~= title then
			widget.Title = title
		end
	end
	local function setDirty(value: boolean)
		dirty = value
		if dirty then
			pendingBackup = true
			if os.clock() - lastBackup >= 1 then
				flush()
			end
			if backupFailed or not pendingBackup then
				return
			end
		end
		saved.Text = if dirty and project then Language.text("unsaved") else savedStatus()
		UI.paint(
			saved,
			"TextColor3",
			if dirty or not project or project.failed or staleBuild() then "warning" else "muted"
		)
	end
	local function refreshDirty(knownChange: boolean)
		local cleanCopy = project or (if not keepDraft and not detached then opened else nil)
		local clean = not knownChange
			and cleanCopy
			and cleanCopy.name == sourceName
			and cleanCopy.main == main
			and Project.matches(cleanCopy.files, files)
		if clean then
			pendingBackup = false
			checked(function()
				recovery.clear(nil)
			end)
			if not backupFailed then
				setDirty(false)
			end
		else
			setDirty(true)
		end
	end
	local function archive(beforeSwitch: (() -> ())?): string?
		if dirty then
			checked(function()
				recovery.write(files, main, active, sourceName, baseline, renamedFrom)
			end)
			if backupFailed then
				pendingBackup = true
				return saved.Text
			end
		end
		-- Retain the current draft slot if validation or the upgrade fails.
		if beforeSwitch then
			beforeSwitch()
		end
		if dirty then
			recovery.archive()
		end
		return nil
	end
	local function draftList(): { Recovery.Snapshot }
		local ok, items = pcall(recovery.list)
		if not ok then
			warn("ink: " .. tostring(items))
			notify(Language.text("backupFailed"), "error")
			return {}
		end
		return items
	end
	local function refreshDrafts()
		local count = if main == "" then #draftList() else 0
		draftsButton.Visible = count > 0
		draftsButton.Text = Language.text("drafts") .. " (" .. count .. ")"
	end
	local compile: ({ Preview.Step }?) -> ()
	local play = PlayView(right, function(path)
		compile(path)
	end)
	local switch: (string, boolean?) -> ()
	local location, selectionText, lineCount = "", "", ""
	local function fitPosition()
		if active == "" or selectionText == "" then
			position.Text = if active ~= "" then location else ""
			return
		end
		local summary = selectionText
		if lineCount ~= "" then
			local full =
				Language.text("selectionStats", { lines = lineCount, characters = selectionText })
			local size = game:GetService("TextService"):GetTextSize(
				location .. " (" .. full .. ")",
				position.TextSize,
				position.Font,
				Vector2.new(2000, 50)
			)
			if size.X < root.AbsoluteSize.X - 220 then
				summary = full
			end
		end
		position.Text = location .. " (" .. summary .. ")"
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPosition)
	position:GetPropertyChangedSignal("TextSize"):Connect(fitPosition)
	local function showPosition(line: number, column: number, characters: number, lines: number)
		location = Language.text("position", { line = line, column = column })
		selectionText = if characters > 0
			then Language.text(
				if characters == 1 then "oneCharacter" else "characters",
				{ count = characters }
			)
			else ""
		lineCount = if lines > 1 then Language.text("selectedLines", { count = lines }) else ""
		fitPosition()
		if explorer then
			explorer.current(line)
		end
	end
	local code: any
	code = CodeView(root, area, popup, showPosition, function(cursor)
		local dest = Navigation.resolve(docs, active, cursor)
		if not dest then
			return nil
		end
		return function()
			if not files[dest.file] then
				return
			end
			if dest.file ~= active then
				switch(dest.file, nil)
			end
			code.jump(dest.line)
		end
	end, function(text, doc)
		if active == "" then
			return
		end
		local before = changed(active)
		files[active] = text
		if before ~= changed(active) then
			explorer.mark(active)
		end
		docs[active] = doc
		explorer.outline(doc)
		code.symbols(Editor.symbols(docs))
		refreshDirty(changed(active))
		revision += 1
		local version = revision
		result = nil
		notify(Language.text("editing"))
		task.delay(0.28, function()
			if alive and revision == version then
				compile(nil)
			end
		end)
	end, function(open)
		-- The toolbar button shows whether the search bar of the editor is open.
		search.Selected = open
		Controls.tint(search, if open then "accent" else "muted")
	end)
	edit.Activated:Connect(function()
		code.editMenu(edit.AbsolutePosition + Vector2.new(0, 36))
	end)
	search.Activated:Connect(function()
		code.toggleSearch()
	end)
	local function markers()
		local lines = {}
		if result then
			for _, d in result.diagnostics do
				if d.file == active and lines[d.line] ~= "Error" then
					lines[d.line] = d.severity
				end
			end
		end
		code.markers(lines)
	end
	local function showDiagnostic(index: number)
		if not result then
			return
		end
		local items = result.diagnostics
		local d = items[index]
		if not d then
			return
		end
		currentDiagnostic = index
		local prefix = if #items > 1 then `{index}/{#items}   ` else ""
		notify(
			`{prefix}{Language.term(d.severity)}   {d.file}:{d.line}    {d.message}`,
			if d.severity == "Error" then "error" else "warning",
			files[d.file] ~= nil and d.line >= 1
		)
	end
	function compile(path: { Preview.Step }?)
		if main == "" then
			return
		end
		revision += 1
		local ok, output = pcall(Project.compile, ink, files, main)
		if not ok then
			result = nil
			notify(tostring(output), "error")
			play.update(nil, Language.text("failed"), nil)
			return
		end
		result = output
		-- The saved status depends on whether the stored build matches this one.
		if not dirty and not backupFailed then
			setDirty(false)
		end
		currentDiagnostic = 0
		jumped = false
		markers()
		if #output.diagnostics > 0 then
			showDiagnostic(if output.story then 1 else #output.diagnostics)
		else
			notify(Language.text("compiled", { name = main }), "success")
		end
		if files[main] == "" then
			play.update(nil, Language.text("emptyPreview"), {})
		else
			play.update(output.story, nil, path)
		end
	end

	-- After another tool changed the stored files, do to the build what a save
	-- does: write the build of those files, or keep the last build and mark it
	-- as failed when they do not compile. Unsaved text in the editor is not part
	-- of it and stays unsaved. Retry a busy recording only while this exact
	-- revision is open. A retry must never write to a newly opened project.
	local function buildStored()
		lastBuild = os.clock()
		if saving then
			return
		end
		local current = pendingBuild
		pendingBuild = nil
		if not sizes.build or not current or current ~= project then
			return
		end
		local output = result
		if dirty or not output then
			local ok, built = pcall(Project.compile, ink, current.files, current.main)
			output = if ok then built else nil
		end
		if not output then
			return
		end
		local json: string? = output.json
		if json == nil and current.failed then
			return
		elseif json == current.json and not current.failed then
			return
		end
		local ok, stored = pcall(Storage.build, current, json)
		if not ok then
			if tostring(stored) == Language.text("busy") then
				pendingBuild = current
			end
			return
		end
		project = stored
		if not dirty and not backupFailed then
			setDirty(false)
		end
		if json then
			notify(Language.text("autoBuilt"), "success")
		end
	end

	local closeProject: () -> ()
	local tabs: { string } = {}
	local recent: { string } = {}
	local watch: ProjectWatch.Watch? = nil
	local function draw()
		explorer.draw(files, tabs, active, main)
		-- Every change of the open project draws the file list, so the watch
		-- follows the project from here.
		if watch then
			watch.follow(if project then project.folder else nil)
		end
	end
	function switch(name: string, focus: boolean?)
		code.sync()
		Tabs.visit(tabs, recent, active, name)
		active = name
		area.Visible = name ~= ""
		edit.Visible, search.Visible = area.Visible, area.Visible
		explorer.outline(docs[name])
		code.show(name, files[name] or "", docs[name] or Editor.scan(""))
		if name == "" then
			position.Text = ""
		end
		markers()
		draw()
		if focus and name ~= "" then
			code.focus()
		end
	end

	local function close(name: string)
		local index = table.find(tabs, name)
		if not index then
			return
		end
		table.remove(tabs, index)
		Tabs.forget(recent, name)
		if active == name then
			switch(recent[#recent] or tabs[index - 1] or tabs[index] or "", true)
		else
			explorer.drawTabs(tabs, false)
		end
	end
	local function change(sources: Project.Files, name: string, keepEditor: boolean?)
		for file in docs do
			if not sources[file] then
				docs[file] = nil
				code.forget(file)
			end
		end
		for file, text in sources do
			if files[file] ~= text or not docs[file] then
				docs[file] = Editor.scan(text)
			end
		end
		local sameEditor = keepEditor and active == name and files[active] == sources[active]
		files = sources
		code.symbols(Editor.symbols(docs))
		result = nil
		if sameEditor then
			draw()
		else
			switch(name)
		end
		refreshDirty(false)
		compile(nil)
	end
	local function rename(old: string?, text: string): string?
		if main == "" then
			return Language.text("missingMain")
		end
		code.sync()
		local ok, name = pcall(Project.filename, files, text, old)
		if not ok then
			return tostring(name)
		end
		if name == old then
			return nil
		end
		explorer.resetFilter()
		if old then
			local index = table.find(tabs, old)
			if index then
				tabs[index] = name
			end
			if main == old then
				main = name
			end
			for original, current in localNames do
				if current == old then
					localNames[original] = name
				end
			end
			local prev = table.find(recent, old)
			if prev then
				recent[prev] = name
			end
			code.rename(old, name)
			change(Project.rename(files, old, name), if active == old then name else active)
		else
			change(Project.add(files, main, name), name)
			code.jump(1)
		end
		return nil
	end
	local function leaveWarning(): string?
		if dirty then
			return Language.text("keepDraft", { drafts = Controls.projectPath("drafts") })
		elseif main ~= "" and not project then
			return Language.text("noDraft")
		end
		return nil
	end
	local function remove(file: string)
		code.sync()
		local options = {}
		if file == main then
			for name in files do
				if name ~= file then
					table.insert(options, name)
				end
			end
			table.sort(options)
		end
		local last = file == main and #options == 0
		local body = if last
			then Language.text("lastFile")
			elseif file == main then Language.text("chooseMain")
			else Language.text("removeIncludes")
		dialog.show({
			title = Language.text("deleteTitle", { name = file }),
			body = body,
			warning = if last then leaveWarning() else nil,
			confirm = Language.text("delete"),
			danger = true,
			choices = if #options > 0 then options else nil,
			submit = function(choice)
				if last then
					local errorText = archive()
					if errorText then
						return errorText
					end
					closeProject()
					return nil
				end
				local updated, entry = Project.remove(files, file, main, choice)
				local showMain = file == main or file == active
				Tabs.forget(recent, file)
				local index = table.find(tabs, file)
				if index then
					table.remove(tabs, index)
				end
				for original, current in localNames do
					if current == file then
						localNames[original] = ""
					end
				end
				main = entry
				explorer.resetFilter()
				change(updated, if showMain then entry else active)
				return nil
			end,
		})
	end
	local function setMain(file: string)
		if file == main or not files[file] then
			return
		end
		main = file
		refreshDirty(false)
		draw()
		compile({})
	end
	local function renameProject()
		if main == "" or saving then
			return
		end
		code.sync()
		dialog.show({
			title = Language.text("renameProject"),
			body = if project then Language.text("renameHint") else nil,
			confirm = Language.text("rename"),
			initial = Project.nameInput(sourceName),
			submit = function(input)
				local name = Project.trimName(input or "")
				if name == sourceName then
					return nil
				end
				local invalid = Storage.validateName(name, if project then project.folder else nil)
				if invalid then
					return invalid
				end
				setProjectName(name, Project.renameOrigin(renamedFrom, sourceName, name))
				refreshDirty(false)
				return nil
			end,
		})
	end
	local function saveFile(filename: string)
		if saving or not files[filename] then
			return
		end
		code.sync()
		if not project then
			notify(Language.text("saveFirst"), "warning")
			return
		end
		if not changed(filename) then
			return
		end
		saving = true
		local ok, stored = pcall(Storage.saveFile, ink, project, files, localNames, filename)
		saving = false
		if not ok then
			notify(tostring(stored), "error")
			return
		end
		project = stored
		baseline = stored.files
		localNames[filename] = filename
		explorer.mark(filename)
		refreshDirty(false)
		if pendingBackup and not backupFailed then
			flush()
		end
		if stored.failed then
			notify(Language.text(if stored.json then "oldBuild" else "noBuild"), "warning")
		else
			notify(Language.text("saved", { name = filename }), "success")
		end
	end
	local function trackSavedNames()
		localNames = {}
		local original = checkpoint()
		if original then
			for filename in original.files do
				localNames[filename] = filename
			end
		end
	end
	local function canDiscard(file: string?): boolean
		local original = checkpoint()
		if saving or not original or main == "" then
			return false
		end
		if file then
			return Project.discardTarget(original, files, localNames, main, file) ~= nil
		end
		return sourceName ~= original.name
			or main ~= original.main
			or not Project.matches(original.files, files)
	end
	local function discard(file: string?)
		code.sync()
		local original = checkpoint()
		if not original or not canDiscard(file) then
			return
		end
		local target = if file
			then Project.discardTarget(original, files, localNames, main, file)
			else nil
		local reverted: { [string]: string } = {}
		local body: string? = nil
		if target == "" then
			body = Language.text("discardNew")
		elseif target and target ~= file then
			body = Language.text("discardRename", { name = target })
		elseif not file then
			for name, current in localNames do
				if current ~= "" then
					reverted[current] = name
				end
			end
			for name in files do
				if not reverted[name] then
					body = Language.text("discardAdded")
					break
				end
			end
		end
		-- A delayed compile can advance revision without changing any source.
		local reviewed = table.clone(files)
		local reviewedMain, reviewedName = main, sourceName
		dialog.show({
			title = Language.text(
				if file then "discardFileTitle" else "discardAllTitle",
				{ name = file or projectTitle() }
			),
			body = body,
			confirm = Language.text(if file then "discard" else "discardAllConfirm"),
			danger = true,
			submit = function()
				code.sync()
				if
					original ~= checkpoint()
					or main ~= reviewedMain
					or sourceName ~= reviewedName
					or not Project.matches(reviewed, files)
					or not canDiscard(file)
					or (project and not Storage.unchanged(project))
				then
					return Language.text("discardChanged")
				end
				local updated: Project.Files
				if file then
					local restored, entry =
						Project.discardFile(original, files, localNames, main, file)
					if not restored then
						return Language.text("discardChanged")
					end
					updated, main = restored, entry
					if target and target ~= "" then
						localNames[target] = target
						reverted[file] = target
					end
				else
					updated, main = table.clone(original.files), original.main
					setProjectName(original.name, openedRename)
					trackSavedNames()
				end
				Tabs.restore(tabs, reverted, updated)
				Tabs.restore(recent, reverted, updated)
				local nextFile = reverted[active] or active
				for name, text in files do
					if updated[name] ~= text then
						code.forget(name)
					end
				end
				if nextFile ~= "" and not updated[nextFile] then
					nextFile = main
				end
				change(updated, nextFile, true)
				explorer.finishDiscard()
				flush()
				return nil
			end,
		})
	end
	local function load(
		sources: Project.Files,
		filename: string,
		folder: Storage.Revision?,
		file: string?,
		projectName: string?,
		originalName: string?
	)
		revision += 1
		code.reset()
		explorer.reset()
		play.reset()
		files, main, project = sources, filename, folder
		pendingBuild = nil
		detached = nil
		opened = if not folder and main ~= ""
			then { files = table.clone(sources), main = main, name = projectName }
			else nil
		openedRename, keepDraft = originalName, false
		trackSavedNames()
		setProjectName(if folder then folder.name else projectName, originalName)
		save.Visible, footer.Visible = main ~= "", main ~= ""
		docs, tabs, recent = {}, {}, {}
		baseline = if folder then folder.files else table.clone(sources)
		for name, text in files do
			docs[name] = Editor.scan(text)
		end
		code.symbols(Editor.symbols(docs))
		result = nil
		pendingBackup = false
		lastBackup = -math.huge
		switch(if file and files[file] then file else main)
		setDirty(false)
		notify("")
		refreshDrafts()
		compile({})
	end

	function closeProject()
		load({}, "", nil)
	end

	-- A project transition can close several tabs and files. Keep the current
	-- draft before loading the next project, even during the backup delay.
	local function transition(
		key: string,
		action: (string?) -> (),
		destination: string?,
		beforeSwitch: (() -> ())?
	)
		if saving then
			return
		end
		code.sync()
		local updating = key == "updateProject"
		if main == "" and key ~= "new" and not updating then
			action(nil)
			return
		end
		local label = Language.text(key)
		local current = projectTitle()
		local body: string? = nil
		if main ~= "" and key ~= "closeProject" then
			body = Language.text("closeFiles", { name = current })
		end
		if key == "closeProject" then
			label = Language.text("closeTitle", { name = current })
		end
		local confirmKey = if key == "new"
			then "create"
			elseif key == "closeProject" then "close"
			elseif updating then "updateAndOpen"
			elseif key == "openProject" or key == "example" then "open"
			else key
		local warning = leaveWarning()
		if updating then
			warning = Language.text("updateProjectHint")
				.. (if warning then "\n" .. warning else "")
		end
		dialog.show({
			title = label,
			body = if destination then destination .. (if body then "\n" .. body else "") else body,
			warning = warning,
			confirm = Language.text(confirmKey),
			initial = if key == "new" then "" else nil,
			submit = function(input)
				local name: string? = nil
				if key == "new" then
					name = Project.trimName(input or "")
					local invalid = Storage.validateName(name)
					if invalid then
						return invalid
					end
				end
				local problem = archive(beforeSwitch)
				if problem then
					return problem
				end
				action(name)
				return nil
			end,
		})
	end
	local function newProject()
		transition("new", function(name)
			load({ ["main.ink"] = "" }, "main.ink", nil, nil, name)
			code.jump(1)
		end)
	end
	local importer = ImportDialog(root, ink, function(sources, entry)
		code.sync()
		local problem = archive()
		if problem then
			return problem
		end
		load(sources, entry, nil)
		keepDraft = true
		setDirty(true)
		return nil
	end)
	local function importProject(selection: boolean)
		if saving then
			return
		end
		code.sync()
		local closing = if main ~= ""
			then Language.text("importClosing", { name = projectTitle() })
			else nil
		importer.show(selection, closing, leaveWarning())
	end
	local settingsVisible = Preferences.mount(
		root,
		gear,
		settings,
		sizes,
		code.searchHistory,
		function()
			UI.setSize(root, sizes.ui)
			code.resize(sizes.code)
			if active == "" then
				position.Text = ""
			end
			draw()
		end
	)
	code.resize(sizes.code)

	local function openFolder(folder: Folder, file: string?)
		popup.hide()
		local current = project
		if current and folder == current.folder then
			local ok, unchanged = pcall(Storage.unchanged, current)
			if ok and unchanged then
				local target = if file then localNames[file] else main
				if target and files[target] then
					if target ~= active then
						switch(target)
					end
				else
					notify(Language.text("removedFile"), "warning")
				end
				return
			end
		end
		local ok, nextProject, update = pcall(Storage.reviewOpen, folder)
		if not ok then
			notify(tostring(nextProject), "error")
			return
		end
		local label = if update
			then folder.Name
			else folder.Name .. " / " .. (file or nextProject.main)
		transition(if update then "updateProject" else "openProject", function()
			load(table.clone(nextProject.files), nextProject.main, nextProject, file)
		end, label, update or function()
			if not Storage.unchanged(nextProject) then
				error(Language.text("changed"), 0)
			end
		end)
	end
	local libraryChanged: () -> ()
	local setup = SetupDialog(root, ink, openFolder, function()
		libraryChanged()
	end)

	-- Reopen only the original folder. A different folder with the same name
	-- must go through the normal overwrite review.
	local function refreshProject()
		local previous = project or detached
		if not previous or saving then
			return
		end
		local ok, current = pcall(Storage.open, previous.folder)
		local restored: Storage.Revision? = if ok then current else nil
		local outside = project ~= nil
			and restored ~= nil
			and (
				restored.main ~= previous.main
				or not Project.matches(previous.files, restored.files)
			)
		local sameContents = restored and Storage.sameContents(previous, restored)
		local same = restored and sameContents and restored.name == previous.name
		if (project and same) or (detached and not restored) then
			return
		end
		code.sync()
		-- A folder-only rename (including Undo) leaves tabs, edits and preview intact.
		if project and restored and sameContents then
			project = restored
			if renamedFrom and sourceName ~= restored.name then
				setProjectName(sourceName, restored.name)
			else
				setProjectName(restored.name, nil)
			end
			refreshDirty(false)
			return
		end
		local incoming: Project.Files? = nil
		if restored then
			if detached then
				if
					same
					or (
						sourceName == restored.name
						and main == restored.main
						and Project.matches(files, restored.files)
					)
				then
					incoming = files
				end
			elseif not dirty then
				incoming = table.clone(restored.files)
			elseif restored.main == previous.main and restored.name == previous.name then
				incoming = Project.reconcile(previous.files, files, restored.files)
			end
		end
		popup.hide()
		dialog.dismiss()
		baseline = if restored then restored.files else {}
		local merged: Project.Files? = if incoming and (not dirty or incoming[main])
			then incoming
			else nil
		if not restored or not merged then
			project, detached = nil, previous
			draw()
			setDirty(true)
			notify(Language.text("historyDraft"), "warning")
			return
		end

		local entry = if dirty then main else restored.main
		local recompile = entry ~= main or not Project.matches(merged, files)
		project, detached = restored, nil
		if not dirty then
			setProjectName(restored.name, nil)
		end
		if not dirty or Project.matches(merged, baseline) then
			trackSavedNames()
		else
			for name in previous.files do
				if not baseline[name] then
					localNames[name] = nil
				end
			end
			for name in baseline do
				if not previous.files[name] then
					localNames[name] = name
				end
			end
		end
		if recompile then
			for i = #tabs, 1, -1 do
				if not merged[tabs[i]] then
					Tabs.forget(recent, tabs[i])
					table.remove(tabs, i)
				end
			end
			main = entry
			change(merged, if active == "" or merged[active] then active else entry)
		else
			draw()
			refreshDirty(false)
			if dirty then
				notify(Language.text("unsaved"), "warning")
			else
				notify(savedStatus(), "muted")
			end
		end
		if outside then
			pendingBuild = restored
			buildStored()
		end
	end

	local picker = Projects(root, {
		manage = setup.manage,
		open = openFolder,
		confirm = dialog.show,
		current = function()
			return project, sourceName, dirty
		end,
		changed = function(folder, name)
			if not project or project.folder ~= folder then
				return
			end
			if name then
				project.name = name
				setProjectName(name, nil)
				refreshDirty(false)
			elseif dirty then
				refreshProject()
			else
				closeProject()
			end
		end,
	})
	local offer = SetupOffer.watch(function(available)
		explorer.offerSetup(available)
	end)
	local stopHistory: () -> ()
	stopHistory, libraryChanged = PlaceHistory.watch(widget, function(changes)
		setup.refresh(changes)
		if main == "" then
			offer.check()
			explorer.refreshWelcome()
		end
		if changes.files or changes.projects or changes.starter then
			refreshProject()
		end
		if changes.projects or changes.starter then
			picker.refresh()
		end
	end)

	-- A sync tool or an edit in Explorer changes the stored project without an
	-- entry in the place history. The open project follows it as it follows Undo.
	local following = ProjectWatch.new(widget, function()
		if saving then
			return false
		end
		refreshProject()
		return true
	end)
	watch = following
	following.follow(if project then project.folder else nil)

	local function requestCloseProject()
		transition("closeProject", closeProject)
	end

	local function showProjects()
		code.sync()
		picker.show()
	end
	local projectActions: { Controls.Item } = {
		{ key = "new", action = newProject },
		{ key = "openProject", action = showProjects },
		{
			key = "import",
			action = function()
				importProject(false)
			end,
		},
		{
			key = "example",
			action = function()
				transition("example", function(_)
					load({ ["main.ink"] = Project.example }, "main.ink", nil)
				end)
			end,
		},
	}

	explorer = Explorer(root, left, right, toggleFiles, togglePreview, popup, {
		projectActions = projectActions,
		showSetup = setup.show,
		watchSetup = function(shown)
			if shown and alive and widget.Enabled then
				return offer.start()
			end
			offer.stop()
			return false
		end,
		linked = function()
			return project ~= nil
		end,
		saveFile = saveFile,
		canDiscard = canDiscard,
		discard = discard,
		renameProject = renameProject,
		closeProject = requestCloseProject,
		changed = changed,
		move = function(file, index)
			Tabs.move(tabs, file, index)
			if active == file then
				explorer.drawTabs(tabs, true)
				code.focus()
			else
				switch(file, true)
			end
		end,
		open = function(name)
			if name == active then
				code.focus()
			else
				switch(name, true)
			end
		end,
		close = close,
		remove = remove,
		main = setMain,
		editFile = function(file)
			dialog.show({
				title = Language.text(if file then "renameFile" else "add"),
				confirm = Language.text(if file then "rename" else "create"),
				initial = if file then string.sub(file, 1, -5) else "",
				extension = if file then string.sub(file, -4) else ".ink",
				submit = function(input)
					return rename(file, input or "")
				end,
			})
		end,
		jump = code.jump,
		closeOthers = function(file)
			tabs = { file }
			recent = { file }
			switch(file, nil)
		end,
		closeAll = function()
			tabs = {}
			recent = {}
			switch("", nil)
		end,
	})

	local function saveProject(name: string, replacement: Storage.Revision?): string?
		code.sync()
		if main == "" or saving then
			return Language.text("busy")
		end
		if not result then
			compile(nil)
		end
		saving = true
		local version = revision
		local ok, stored = pcall(
			Storage.save,
			table.clone(files),
			main,
			if result then result.json else nil,
			project,
			name,
			replacement
		)
		saving = false
		if not ok then
			return tostring(stored)
		end
		project, detached = stored, nil
		opened, openedRename, keepDraft = nil, nil, false
		baseline = stored.files
		draw()
		trackSavedNames()
		setProjectName(stored.name, nil)
		if revision ~= version then
			setDirty(true)
			return nil
		end
		pendingBackup = false
		checked(function()
			recovery.clear(nil)
		end)
		if not backupFailed then
			setDirty(false)
		end
		if not stored.failed then
			notify(
				Language.text("savedTo", { path = Controls.code(Controls.location(stored.folder)) }),
				"success",
				nil,
				true
			)
		end
		return nil
	end
	local function requestSave()
		if main == "" or saving then
			return
		end
		local problem = if project
			then saveProject(sourceName or project.name, nil)
			else SaveDialog(sourceName, dialog.show, saveProject)
		if problem then
			notify(problem, "error")
		end
	end
	save.Activated:Connect(requestSave)
	diagnostic.Activated:Connect(function()
		if not result or #result.diagnostics == 0 then
			return
		end
		if jumped then
			showDiagnostic(currentDiagnostic % #result.diagnostics + 1)
		else
			showDiagnostic(currentDiagnostic)
		end
		jumped = true
		local d = result.diagnostics[currentDiagnostic]
		if d and files[d.file] then
			if d.file ~= active then
				switch(d.file)
			end
			code.jump(d.line)
		end
	end)
	closeProject()
	local drafts = Drafts(root, function(snapshot)
		transition("restore", function(_)
			local ok = pcall(recovery.restore, snapshot)
			if not ok then
				notify(Language.text("backupFailed"), "error")
				refreshDrafts()
				return
			end
			local draft = snapshot.draft
			load(
				table.clone(draft.files),
				draft.main,
				nil,
				draft.active,
				draft.project,
				draft.renamedFrom
			)
			for _, file in draft.modified or {} do
				baseline[file] = nil
			end
			keepDraft = true
			draw()
			setDirty(true)
		end, Project.title(snapshot.draft.project))
	end, function(snapshot, label)
		dialog.show({
			title = Language.text("discardTitle"),
			body = label,
			confirm = Language.text("delete"),
			danger = true,
			submit = function()
				local ok = pcall(recovery.clear, snapshot)
				if not ok then
					return Language.text("backupFailed")
				end
				refreshDrafts()
				return nil
			end,
		})
	end, placeId == 0)
	local function showDrafts()
		drafts.show(draftList())
		refreshDrafts()
	end
	draftsButton.Activated:Connect(showDrafts)
	projects.Activated:Connect(function()
		local items = table.clone(projectActions)
		if Storage.hasSources() then
			table.insert(items, 4, {
				key = "importSources",
				action = function()
					importProject(true)
				end,
			})
		end
		local count = #draftList()
		if count > 0 then
			table.insert(items, {
				key = "drafts",
				label = Language.text("drafts") .. " (" .. count .. ")",
				section = true,
				action = showDrafts,
			})
		end
		table.insert(items, {
			key = "manageLibraries",
			section = true,
			heading = Language.text("thisPlace"),
			action = setup.showLibraries,
		})
		table.insert(items, {
			key = "starterSetup",
			label = setup.starterLabel(),
			action = setup.show,
		})
		if main ~= "" then
			table.insert(items, {
				key = "renameProject",
				section = true,
				heading = projectTitle(),
				action = renameProject,
			})
			table.insert(items, { key = "closeProject", action = requestCloseProject })
		end
		popup.show(projects.AbsolutePosition + Vector2.new(0, 36), items, 314)
	end)
	local function blocked()
		return saving
			or setup.visible()
			or settingsVisible()
			or picker.visible()
			or importer.visible()
			or dialog.visible()
			or drafts.visible()
	end
	-- Selection inside the open project follows the user. Merely selecting
	-- another folder must not replace the current project.
	local function follow()
		if not widget.Enabled or blocked() then
			return
		end
		local folder, file = Storage.selected()
		local target = if file then localNames[file] else nil
		if
			project
			and folder == project.folder
			and target
			and files[target]
			and target ~= active
		then
			switch(target)
		end
	end
	local selection = Selection.SelectionChanged:Connect(follow)

	-- The toolbar and shortcut open the selection. Browsing Explorer alone never switches projects.
	local function activate()
		widget.Enabled = true
		if blocked() then
			return
		end
		local folder, file = Storage.selected()
		if folder and (not project or project.folder ~= folder or file) then
			openFolder(folder, file)
		end
	end
	local function visibility(initial: boolean?)
		if widget.Enabled then
			Storage.preloadIcon()
			if not initial and main == "" then
				explorer.refreshWelcome()
			end
			refreshDrafts()
		else
			offer.stop()
			code.sync()
			flush()
			popup.hide()
		end
	end
	local blur = widget.WindowFocusReleased:Connect(popup.hide)
	local enabled = widget:GetPropertyChangedSignal("Enabled"):Connect(visibility)
	visibility(true)
	local heartbeat = RunService.Heartbeat:Connect(function()
		if pendingBackup and os.clock() - lastBackup >= (if backupFailed then 10 else 1) then
			flush()
		end
		if pendingBuild and os.clock() - lastBuild >= 1 then
			buildStored()
		end
		if widget.Enabled then
			play.tick()
		end
	end)
	local theme = Theme.changed(function()
		UI.recolor(widget)
		code.recolor()
		brand.ImageContent = Logo.get() or brand.ImageContent
	end)
	local function dispose()
		code.sync()
		flush()
		alive = false
		offer.stop()
		stopHistory()
		following.stop()
		theme:Disconnect()
		heartbeat:Disconnect()
		selection:Disconnect()
		enabled:Disconnect()
		blur:Disconnect()
		widget.Title = originalTitle
		root:Destroy()
	end
	local function command(key: string)
		if not alive or blocked() then
			return
		end
		if key == "openProject" then
			widget.Enabled = true
			popup.hide()
			showProjects()
			return
		end
		if not widget.Enabled or main == "" then
			return
		end
		popup.hide()
		if key == "save" then
			requestSave()
		elseif active ~= "" then
			if key == "saveFile" then
				saveFile(active)
			elseif key == "closeTab" then
				close(active)
			else
				code.command(key)
			end
		end
	end
	return dispose, command, activate
end
