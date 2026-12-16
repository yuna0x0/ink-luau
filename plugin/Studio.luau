--!strict

local RunService = game:GetService("RunService")
local ScriptEditorService = game:GetService("ScriptEditorService")
local Selection = game:GetService("Selection")
local Editor = require(script.Parent.core.Editor)
local Language = require(script.Parent.core.Language)
local Project = require(script.Parent.core.Project)
local Preview = require(script.Parent.core.Preview)
local Storage = require(script.Parent.Storage)
local Theme = require(script.Parent.Theme)
local UI = require(script.Parent.UI)
local CodeView = require(script.Parent.CodeView)
local Logo = require(script.Parent.Logo)
local PlayView = require(script.Parent.PlayView)

local px = UDim2.fromOffset

return function(widget: DockWidgetPluginGui, ink: any)
	local root = UI.frame(widget, "Workspace", px(0, 0), UDim2.fromScale(1, 1), "line")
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
		UI.text(bar, "Name", "ink", px(16, 0), px(43, 48), "text", Enum.Font.GothamBold, 23)
	end
	UI.frame(bar, "Divider", px(63, 12), px(1, 25), "line")
	local actions = UI.row(bar, "Actions", px(72, 0), UDim2.new(1, -86, 1, 0))
	local new = UI.fit(actions, "New", Language.text("new"), 31, "flat")
	local import = UI.fit(actions, "Import", Language.text("import"), 31, "flat")
	local open = UI.fit(actions, "Open", Language.text("open"), 31, "flat")
	local saved = UI.text(actions, "Saved", "", px(0, 0), UDim2.fromScale(0, 1), "muted", nil, 13)
	saved.TextXAlignment = Enum.TextXAlignment.Right
	UI.make("UIPadding", saved, { PaddingRight = UDim.new(0, 10) })
	UI.fill(saved)
	local save = UI.fit(actions, "Save", Language.text("save"), 31, "primary")
	local left = UI.frame(root, "SourcePanel", px(0, 50), UDim2.new(0.58, -1, 1, -81), "canvas")
	local right =
		UI.frame(root, "Preview", UDim2.new(0.58, 0, 0, 50), UDim2.new(0.42, 0, 1, -81), "panel")
	local tabs = UI.frame(left, "FileBar", px(0, 0), UDim2.new(1, 0, 0, 40), "panel")
	local tabRow = UI.row(tabs, "Row", px(6, 0), UDim2.new(1, -14, 1, 0))
	local list = UI.button(tabRow, "List", "", px(0, 0), px(30, 30), "flat")
	for i = 0, 2 do
		UI.frame(list, "Line", px(8, 9 + i * 5), px(14, 2), "muted")
	end
	local filesBar = UI.scroll(tabRow, "Files", px(0, 0), UDim2.fromScale(0, 1))
	UI.fill(filesBar)
	filesBar.ScrollingDirection = Enum.ScrollingDirection.X
	filesBar.ScrollBarThickness = 3
	local entry = UI.fit(tabRow, "Entry", Language.text("setMain"), 29)
	local area = UI.frame(left, "Page", px(0, 40), UDim2.new(1, 0, 1, -40), "canvas")
	area.ClipsDescendants = true
	local footer =
		UI.frame(root, "Footer", UDim2.new(0, 0, 1, -30), UDim2.new(1, 0, 0, 30), "footer")
	local footerRow = UI.row(footer, "Row", px(12, 0), UDim2.new(1, -24, 1, 0))
	local status = UI.button(footerRow, "Status", "", px(0, 0), UDim2.fromScale(0, 1), "flat")
	UI.fill(status)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextTruncate = Enum.TextTruncate.AtEnd
	local position =
		UI.text(footerRow, "Position", "", px(0, 0), UDim2.fromScale(0, 1), "muted", nil, 12)
	position.AutomaticSize = Enum.AutomaticSize.X
	position.TextTruncate = Enum.TextTruncate.None

	local files: Project.Files = {}
	local docs: { [string]: Editor.Document } = {}
	local main, active = "", ""
	local project: Storage.Revision? = nil
	local dirty = false
	local result: Project.Result? = nil
	local revision = 0
	local alive = true
	local currentDiagnostic = 0
	local jumped = false
	local function notify(message: string, role: string?)
		status.Text = message
		UI.paint(status, "TextColor3", role or "muted")
	end
	local function setDirty(value: boolean)
		dirty = value
		saved.Text = if dirty
			then Language.text("unsaved")
			elseif project then Language.text("saved", { name = project.folder.Name })
			else Language.text("memory")
	end
	local compile: ({ Preview.Step }?) -> ()
	local play = PlayView(right, function(path)
		compile(path)
	end)
	local function showPosition(line: number, column: number)
		position.Text = Language.text("position", { line = line, column = column })
	end
	local code: any
	code = CodeView(area, showPosition, function(text, doc)
		files[active] = text
		docs[active] = doc
		code.symbols(Editor.symbols(docs))
		setDirty(true)
		revision += 1
		local version = revision
		result = nil
		notify(Language.text("editing"))
		task.delay(0.28, function()
			if alive and revision == version then
				compile(nil)
			end
		end)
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
			if d.severity == "Error" then "error" else "warning"
		)
	end
	function compile(path: { Preview.Step }?)
		revision += 1
		local ok, output = pcall(Project.compile, ink, files, main)
		if not ok then
			result = nil
			notify(tostring(output), "error")
			play.update(nil, Language.text("failed"), nil)
			return
		end
		result = output
		currentDiagnostic = 0
		jumped = false
		markers()
		if #output.diagnostics > 0 then
			showDiagnostic(if output.story then 1 else #output.diagnostics)
		else
			notify(Language.text("compiled", { name = main }), "success")
		end
		play.update(output.story, nil, path)
	end

	local switch: (string) -> ()
	local drawTabs: () -> ()
	local ask: (string, string, () -> ()) -> ()
	-- The files that have a tab, and where it is
	local shown: { [string]: boolean } = {}
	local places: { [string]: { x: number, width: number } } = {}
	local last = 0

	local function names(): { string }
		local list: { string } = {}
		for filename in files do
			table.insert(list, filename)
		end
		table.sort(list)
		return list
	end

	-- The tab to show when the one of `name` goes
	local function neighbor(name: string): string
		local found: string? = nil
		local passed = false
		for _, filename in names() do
			if filename == name then
				passed = true
			elseif shown[filename] then
				found = filename
				if passed then
					break
				end
			end
		end
		return found or main
	end

	-- Only the tab goes. The file stays in the project.
	local function close(name: string)
		local next = neighbor(name)
		shown[name] = nil
		if name == active then
			switch(next)
		else
			drawTabs()
		end
	end

	-- Continues with other files of the same project.
	local function change(sources: Project.Files, name: string)
		for filename in docs do
			if not sources[filename] then
				docs[filename] = nil
				shown[filename] = nil
			end
		end
		for filename, text in sources do
			if files[filename] ~= text or not docs[filename] then
				docs[filename] = Editor.scan(text)
			end
		end
		files = sources
		code.symbols(Editor.symbols(docs))
		result = nil
		setDirty(true)
		switch(name)
		compile(nil)
	end

	-- A field for a name, in the place of the tab. Without `old`, it adds a file.
	local function rename(old: string?)
		local place = old and places[old]
		local pos = if place then place.x else last
		local width = math.max(140, if place then place.width else 0)
		local field: TextBox = UI.make("TextBox", filesBar, {
			Name = "Rename",
			Position = px(pos, 4),
			Size = px(width, 30),
			BackgroundTransparency = 0,
			BackgroundColor3 = "currentLine",
			TextColor3 = "text",
			PlaceholderColor3 = "dim",
			PlaceholderText = "story.ink",
			Text = old or "",
			TextSize = 13,
			Font = Enum.Font.GothamMedium,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			ZIndex = 3,
		})
		UI.make("UICorner", field, { CornerRadius = UDim.new(0, 5) })
		UI.make("UIStroke", field, {
			Color = "accent",
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		filesBar.CanvasSize = px(math.max(filesBar.CanvasSize.X.Offset, pos + width + 8), 0)
		filesBar.CanvasPosition = Vector2.new(math.max(0, pos - 15), 0)
		field.FocusLost:Connect(function(_, input)
			local text = field.Text
			field:Destroy()
			if not alive then
				return
			end
			local canceled = input and input.KeyCode == Enum.KeyCode.Escape
			if canceled or text == (old or "") then
				drawTabs()
				return
			end
			local ok, name = pcall(Project.filename, files, text, old)
			if not ok then
				drawTabs()
				notify(tostring(name), "error")
			elseif old then
				local sources = Project.rename(files, old, name)
				if main == old then
					main = name
				end
				change(sources, name)
			else
				change(Project.add(files, main, name), name)
				-- Later, so that the Enter key does not type a line into the file
				task.delay(0.1, function()
					if alive and active == name then
						code.jump(1)
					end
				end)
			end
		end)
		field:CaptureFocus()
		-- Typing replaces the name and keeps the extension.
		field.SelectionStart = 1
		field.CursorPosition = #string.gsub(field.Text, "%.ink$", "") + 1
	end

	-- All files of the project, also those without a tab
	local function showFiles()
		local back = UI.button(root, "FilesBack", "", px(0, 0), UDim2.fromScale(1, 1), "flat")
		back.ZIndex = 14
		back.BackgroundTransparency = 1
		local function hide()
			back:Destroy()
		end
		back.Activated:Connect(hide)
		local list = names()
		local height = math.min(#list, 8) * 34 + 8
		local menu = UI.frame(back, "Files", px(6, 89), px(340, height), "panel")
		menu.ZIndex = 15
		menu.Active = true
		UI.make("UICorner", menu, { CornerRadius = UDim.new(0, 7) })
		UI.make("UIStroke", menu, { Color = "line" })
		local scroll = UI.scroll(menu, "List", px(4, 4), UDim2.new(1, -8, 1, -8))
		scroll.CanvasSize = px(0, #list * 34)
		for i, filename in list do
			local row = UI.row(scroll, "Row", px(0, (i - 1) * 34), UDim2.new(1, -6, 0, 34))
			local file = UI.button(row, "File", filename, px(0, 0), px(0, 30), "flat")
			UI.fill(file)
			UI.make("UIPadding", file, { PaddingLeft = UDim.new(0, 8) })
			file.TextXAlignment = Enum.TextXAlignment.Left
			file.TextTruncate = Enum.TextTruncate.AtEnd
			UI.paint(file, "TextColor3", if filename == active then "accent" else "text")
			file.Activated:Connect(function()
				hide()
				switch(filename)
			end)
			local edit = UI.fit(row, "Rename", Language.text("rename"), 28, "flat")
			UI.paint(edit, "TextColor3", "muted")
			edit.Activated:Connect(function()
				hide()
				if filename ~= active then
					switch(filename)
				end
				rename(filename)
			end)
			-- Another file has to become the main file before this one can go.
			if filename ~= main then
				local delete = UI.fit(row, "Delete", Language.text("delete"), 28, "flat")
				UI.paint(delete, "TextColor3", "error")
				delete.Activated:Connect(function()
					hide()
					local question = Language.text("deleteTitle", { name = filename })
					ask(question, Language.text("delete"), function()
						local next = if filename == active then neighbor(filename) else active
						change(Project.remove(files, filename), next)
					end)
				end)
			end
		end
	end
	list.Activated:Connect(showFiles)

	local clicked, clickedAt = "", 0
	function drawTabs()
		UI.clear(filesBar)
		table.clear(places)
		local count = 0
		for _ in shown do
			count += 1
		end
		local pos = 2
		for _, filename in names() do
			if not shown[filename] then
				continue
			end
			local closable = count > 1
			local width = math.clamp(#filename * 8 + 24, 80, 200) + (if closable then 18 else 0)
			local button = UI.button(filesBar, "File", filename, px(pos, 3), px(width, 32), "flat")
			button.TextTruncate = Enum.TextTruncate.AtEnd
			UI.paint(button, "TextColor3", if filename == active then "text" else "muted")
			if closable then
				UI.make("UIPadding", button, { PaddingRight = UDim.new(0, 20) })
				local cross =
					UI.button(filesBar, "Close", "×", px(pos + width - 25, 9), px(20, 20), "flat")
				cross.ZIndex = 2
				cross.TextSize = 16
				UI.paint(cross, "TextColor3", "muted")
				cross.Activated:Connect(function()
					close(filename)
				end)
			end
			-- A double-click renames. The first click replaces the buttons.
			button.Activated:Connect(function()
				if clicked == filename and os.clock() - clickedAt < 0.4 then
					clicked = ""
					button.Visible = false
					rename(filename)
					return
				end
				clicked, clickedAt = filename, os.clock()
				if filename ~= active then
					switch(filename)
				end
			end)
			if filename == active then
				UI.frame(filesBar, "Selected", px(pos + 7, 37), px(width - 14, 2), "accent")
			end
			places[filename] = { x = pos, width = width }
			pos += width + 4
		end
		last = pos
		local add = UI.button(filesBar, "Add", "+", px(pos, 5), px(28, 28), "flat")
		add.TextSize = 18
		UI.paint(add, "TextColor3", "muted")
		add.Activated:Connect(function()
			add.Visible = false
			rename(nil)
		end)
		filesBar.CanvasSize = px(pos + 34, 0)
		local place = places[active]
		filesBar.CanvasPosition = Vector2.new(if place then math.max(0, place.x - 15) else 0, 0)
		entry.Text = Language.text(if active == main then "main" else "setMain")
		UI.paint(entry, "TextColor3", if active == main then "success" else "text")
	end
	function switch(name: string)
		active = name
		shown[name] = true
		code.show(files[name], docs[name])
		showPosition(1, 1)
		markers()
		drawTabs()
	end
	local function load(
		sources: Project.Files,
		filename: string,
		folder: Storage.Revision?,
		file: string?
	)
		files, main, project = sources, filename, folder
		docs, shown = {}, {}
		for name, text in files do
			docs[name] = Editor.scan(text)
			shown[name] = true
		end
		code.symbols(Editor.symbols(docs))
		result = nil
		switch(if file and files[file] then file else main)
		setDirty(false)
		compile({})
	end

	local overlay = UI.frame(root, "Confirm", px(0, 0), UDim2.fromScale(1, 1), "canvas")
	overlay.BackgroundTransparency = 0.22
	overlay.Visible = false
	overlay.Active = true
	overlay.ZIndex = 20
	local modal = UI.frame(overlay, "Dialog", UDim2.new(0.5, -169, 0.5, -64), px(338, 128), "panel")
	UI.make("UICorner", modal, { CornerRadius = UDim.new(0, 9) })
	local title =
		UI.text(modal, "Title", "", px(19, 12), px(306, 44), "text", Enum.Font.GothamMedium, 18)
	title.TextWrapped = true
	local answers = UI.row(modal, "Answers", px(18, 75), UDim2.new(1, -36, 0, 34))
	UI.fill(UI.make("Frame", answers, { Name = "Space" }))
	local cancel = UI.fit(answers, "Cancel", Language.text("cancel"), 34, "flat")
	local accept = UI.fit(answers, "Accept", "", 34, "danger")
	local pending: (() -> ())? = nil
	-- Asks before an action that loses something.
	function ask(question: string, answer: string, action: () -> ())
		title.Text = question
		accept.Text = answer
		pending = action
		overlay.Visible = true
	end
	local function replace(action: () -> ())
		if dirty then
			ask(Language.text("discardTitle"), Language.text("discard"), action)
		else
			action()
		end
	end
	cancel.Activated:Connect(function()
		pending = nil
		overlay.Visible = false
	end)
	accept.Activated:Connect(function()
		local action = pending
		pending = nil
		overlay.Visible = false
		if action then
			action()
		end
	end)
	new.Activated:Connect(function()
		replace(function()
			load({ ["main.ink"] = "" }, "main.ink", nil)
			code.jump(1)
		end)
	end)
	import.Activated:Connect(function()
		local ok, source, name = pcall(Storage.import)
		if not alive then
			return
		end
		if not ok then
			notify(tostring(source), "error")
		elseif source and name then
			replace(function()
				load(source, name, nil)
			end)
		end
	end)
	local function openSelected()
		local ok, source, name, folder, file = pcall(Storage.open)
		if not ok then
			notify(tostring(source), "warning")
		else
			replace(function()
				load(source, name, folder, file)
			end)
		end
	end
	open.Activated:Connect(openSelected)
	entry.Activated:Connect(function()
		if active == main then
			return
		end
		main = active
		setDirty(true)
		drawTabs()
		compile({})
	end)
	save.Activated:Connect(function()
		if not result then
			compile(nil)
		end
		if not result or not result.json then
			showDiagnostic(currentDiagnostic)
			return
		end
		local ok, revisionData = pcall(Storage.save, files, main, result.json, project)
		if not ok then
			setDirty(true)
			notify(tostring(revisionData), "error")
			return
		end
		project = revisionData
		setDirty(false)
		notify(Language.text("savedTo", { path = revisionData.folder:GetFullName() }), "success")
	end)
	status.Activated:Connect(function()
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
	load({ ["main.ink"] = Project.example }, "main.ink", nil)

	-- Shows the ink file that is selected in the Explorer. A click never replaces
	-- unsaved changes.
	local function follow()
		if not widget.Enabled then
			return
		end
		local folder, file = Storage.selected()
		if not folder then
			return
		elseif project and project.folder == folder then
			if file and files[file] and file ~= active then
				switch(file)
			end
		elseif dirty then
			notify(Language.text("saveFirst", { name = folder.Name }), "warning")
		else
			local ok, source, name, stored, shown = pcall(Storage.open)
			if ok then
				load(source, name, stored, shown)
			else
				notify(tostring(source), "warning")
			end
		end
	end
	local selection = Selection.SelectionChanged:Connect(follow)

	-- A double-click on an ink file opens it as a script. Show it here instead.
	local opened = ScriptEditorService.TextDocumentDidOpen:Connect(function(document)
		local found, file = pcall(document.GetScript, document)
		if not found or not file or not Storage.isFile(file) then
			return
		end
		task.spawn(pcall, document.CloseAsync, document)
		Selection:Set({ file })
		widget.Enabled = true
		if project and project.folder == Storage.selected() then
			follow()
		else
			openSelected()
		end
	end)
	local enabled = widget:GetPropertyChangedSignal("Enabled"):Connect(follow)
	local heartbeat = RunService.Heartbeat:Connect(function()
		if widget.Enabled then
			play.tick()
		end
	end)
	local theme = Theme.changed(function()
		UI.recolor(widget)
		code.recolor()
		brand.ImageContent = Logo.get() or brand.ImageContent
	end)
	return function()
		alive = false
		theme:Disconnect()
		heartbeat:Disconnect()
		selection:Disconnect()
		opened:Disconnect()
		enabled:Disconnect()
		root:Destroy()
	end
end
