--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Selection = game:GetService("Selection")
local RunService = game:GetService("RunService")
local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local Libraries = require(script.Parent.Libraries)
local LibraryChanges = require(script.Parent.LibraryChanges)
local Noob = require(script.Parent.Noob)
local PlaceHistory = require(script.Parent.PlaceHistory)
local Setup = require(script.Parent.PlaceSetup)
local Links = require(script.Parent.StoryLinks)
local Storage = require(script.Parent.Storage)
local Removal = require(script.Parent.StarterRemoval)
local RemovalTree = require(script.Parent.RemovalTree)
local UI = require(script.Parent.UI)
local Tour = require(script.Parent.Tour)
local px = UDim2.fromOffset
local t = Language.text
local WIDTH = 588
local CONTENT = WIDTH - 56

local function character(parent: Instance, y: number)
	local view = UI.make("ViewportFrame", parent, {
		Name = "Character",
		Position = px(0, y),
		Size = px(140, 152),
		BackgroundColor3 = "canvas",
		BackgroundTransparency = 0,
		Ambient = Color3.fromRGB(200, 200, 200),
		LightDirection = Vector3.new(-1, -1, 1),
	})
	UI.make("UICorner", view, { CornerRadius = UDim.new(0, 6) })
	local model = Noob.create()
	model.Parent = view
	local target = Vector3.new(0, -0.45, 0)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 32
	camera.CFrame = CFrame.lookAt(Vector3.new(5, 2.4, -11), target)
	view.CurrentCamera = camera
	camera.Parent = view
end

local states: { [string]: { key: string, role: string } } = {
	bundled = { key = "updatesWith", role = "text" },
	managed = { key = "managedBy", role = "success" },
	unmanaged = { key = "manualLib", role = "text" },
	external = { key = "externalLib", role = "text" },
	custom = { key = "customLib", role = "text" },
	modified = { key = "modifiedLib", role = "warning" },
	unknown = { key = "modifiedLib", role = "warning" },
	incomplete = { key = "incompleteLib", role = "warning" },
	incompatible = { key = "incompatibleLib", role = "warning" },
}

return function(
	root: Frame,
	ink: any,
	openFolder: (Folder, string?) -> (),
	libraryChanged: (() -> ())?
)
	local shield, panel, title = Controls.dialog(root, "Setup", t("starterSetup"), WIDTH, false)
	local content = UI.scroll(panel, "Content", px(22, 56), px(WIDTH - 40, 0))
	content.ScrollingDirection = Enum.ScrollingDirection.Y
	local footer = UI.row(panel, "Actions", UDim2.new(0, 16, 1, -52), px(WIDTH - 32, 36), 10)
	local other = UI.fit(footer, "Other", "", 36, "flat")
	UI.fill(UI.make("Frame", footer, { Name = "Space" }))
	local cancel = UI.fit(footer, "Cancel", t("close"), 36, "flat")
	local accept = UI.fit(footer, "Accept", "", 36, "primary")
	local remove = UI.fit(footer, "ConfirmRemoval", t("removeStarter"), 36, "danger")
	remove.Visible = false
	local step: () -> ()
	local secondary: () -> ()
	local back: () -> ()
	local y = 0
	local busy = false
	local page = "starter"
	local libraryScroll = Vector2.zero
	-- Observe displayed copies only. Explorer edits have their own waypoint names.
	local watching: { RBXScriptConnection } = {}
	local function disconnect()
		for _, connection in watching do
			connection:Disconnect()
		end
		table.clear(watching)
	end
	shield.Destroying:Connect(disconnect)
	local function observe(entries: { Libraries.Entry })
		disconnect()
		if not libraryChanged then
			return
		end
		local function changed()
			if not busy and shield.Visible and libraryChanged then
				libraryChanged()
			end
		end
		local tagged: { [Instance]: boolean } = {}
		local function watchItem(item: Instance)
			tagged[item] = #item:GetTags() > 0
			table.insert(watching, item.AttributeChanged:Connect(changed))
			table.insert(watching, item.Changed:Connect(changed))
		end
		for _, entry in entries do
			if entry.bundled then
				continue
			end
			local item = entry.root
			watchItem(item)
			table.insert(watching, item.AncestryChanged:Connect(changed))
			table.insert(watching, item.DescendantAdded:Connect(changed))
			table.insert(watching, item.DescendantRemoving:Connect(changed))
			if
				entry.state ~= "external"
				and (item:GetAttribute("InkManaged") == true or entry.kind == "InkDebugger")
			then
				for _, child in item:GetDescendants() do
					watchItem(child)
				end
			end
		end
		-- Studio does not fire Changed for tag edits. Only tag presence matters.
		local widget = root:FindFirstAncestorWhichIsA("LayerCollector")
		local nextCheck = 0
		table.insert(
			watching,
			RunService.Heartbeat:Connect(function()
				if
					page ~= "libraries"
					or (widget and not widget.Enabled)
					or os.clock() < nextCheck
				then
					return
				end
				nextCheck = os.clock() + 0.25
				for item, hadTags in tagged do
					if (#item:GetTags() > 0) ~= hadTags then
						changed()
						break
					end
				end
			end)
		)
		local server = game:GetService("ServerScriptService")
		local function check(item: Instance)
			if
				item.Name == "InkDebugger"
				or item.Name == "InkRoblox"
				or item.Name == "ink"
				or item:GetAttribute("InkLibrary")
			then
				changed()
			end
		end
		for _, service in { server, game:GetService("ReplicatedStorage") } do
			table.insert(watching, service.ChildAdded:Connect(check))
			table.insert(watching, service.ChildRemoved:Connect(check))
		end
	end
	local returnToPicker: (() -> ())? = nil
	local function hide()
		disconnect()
		shield.Visible = false
		UI.clear(content)
		local resume = returnToPicker
		returnToPicker = nil
		if resume then
			resume()
		end
	end
	local function resize()
		local h = math.clamp(
			y + 124,
			216,
			math.max(
				216,
				math.min(if page == "libraries" then 920 else 700, root.AbsoluteSize.Y - 24)
			)
		)
		panel.Size = px(WIDTH, h)
		content.Size = px(WIDTH - 40, h - 120)
		content.CanvasSize = px(0, y + 4)
	end
	local function enablePrimary(enabled: boolean)
		accept.Interactable, accept.Active, accept.Selectable = enabled, enabled, enabled
		UI.paint(accept, "BackgroundColor3", if enabled then "primary" else "button")
		UI.paint(accept, "TextColor3", if enabled then "primaryText" else "dim")
	end
	local function reset(name: string, nextPage: string?)
		if page == "libraries" then
			libraryScroll = content.CanvasPosition
		end
		page = nextPage or "starter"
		title.Text = name
		enablePrimary(true)
		UI.clear(content)
		content.CanvasPosition = Vector2.zero
		y = 0
		accept.Visible, other.Visible, cancel.Visible, remove.Visible = false, false, true, false
		cancel.Text = t("close")
		back = hide
	end
	local function line(text: string, role: string?, strong: boolean?, inset: number?)
		local x = inset or 0
		local label = UI.text(
			content,
			"Label",
			text,
			px(0, 0),
			px(0, 0),
			role or "text",
			if strong then Enum.Font.BuilderSansBold else Enum.Font.BuilderSans,
			if strong then 18 else 16
		)
		Controls.message(label, text)
		label.TextTruncate = Enum.TextTruncate.None
		y = Controls.wrap(label, x, y, CONTENT - x) + 6
	end
	local function location(path: string, inset: number?, role: string?)
		local x = inset or 0
		local label = UI.text(
			content,
			"Location",
			path,
			px(0, 0),
			px(0, 0),
			role or "muted",
			Enum.Font.RobotoMono,
			15
		)
		label.TextTruncate = Enum.TextTruncate.None
		y = Controls.wrap(label, x, y, CONTENT - x) + 8
	end
	local function component(kind: string, version: string?)
		local row = UI.row(content, "Component", px(0, y), px(322, 36), 12)
		local label = UI.text(
			row,
			"Library",
			kind,
			px(0, 0),
			px(0, 36),
			"text",
			Enum.Font.BuilderSansBold,
			18
		)
		label.AutomaticSize = Enum.AutomaticSize.X
		if version then
			local value = UI.text(
				row,
				"Version",
				version,
				px(0, 0),
				px(0, 36),
				"muted",
				Enum.Font.RobotoMono,
				15
			)
			UI.fill(value)
			Controls.truncated(root, value, value)
		end
	end
	local function divider()
		UI.frame(content, "Divider", px(0, y + 7), px(CONTENT, 1), "line")
		y += 22
	end
	local function problem(key: string)
		local old = content:FindFirstChild("Issue")
		if old and old:IsA("TextLabel") then
			y = old.Position.Y.Offset - 12
			old:Destroy()
		end
		local issue = UI.text(content, "Issue", t(key), px(0, 0), px(0, 0), "error")
		issue.TextTruncate = Enum.TextTruncate.None
		y = Controls.wrap(issue, 0, y + 12, CONTENT)
		resize()
		content.CanvasPosition = Vector2.new(0, y)
		if key == "scriptDenied" or key == "scriptPrompt" then
			if accept.Visible and accept.Interactable then
				accept.Text = t("retry")
			end
		elseif key ~= "placeFailed" and key ~= "starterChanged" and key ~= "starterBusy" then
			enablePrimary(false)
		end
	end
	local function run(callback: () -> ())
		if busy or not shield.Visible then
			return
		end
		busy = true
		local ok, message = pcall(callback)
		busy = false
		if not ok then
			problem(PlaceHistory.failure(message))
		end
	end
	cancel.Activated:Connect(function()
		run(back)
	end)
	accept.Activated:Connect(function()
		if accept.Visible and accept.Interactable then
			run(step)
		end
	end)
	remove.Activated:Connect(function()
		if remove.Visible then
			run(step)
		end
	end)
	other.Activated:Connect(function()
		run(secondary)
	end)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if shield.Visible then
			resize()
		end
	end)
	local function primary(label: string, action: () -> ())
		enablePrimary(true)
		accept.Visible, accept.Text, step = true, label, action
	end
	local function link(label: string, action: () -> ())
		other.Visible, other.Text, secondary = true, label, action
	end

	local setup: (Setup.Plan?) -> ()
	local libraries: () -> ()
	local function overview()
		setup(nil)
	end
	local function debugSettings(handler: Instance, fromLibraries: boolean?)
		local previous = if fromLibraries then libraries else overview
		local current = Libraries.debugMode(handler)
		if not current then
			previous()
			return
		end
		local selected: string = current
		reset(t("debugTitle"), if fromLibraries then "libraryDebug" else "debug")
		cancel.Text, back = t("cancel"), previous
		if fromLibraries and not Setup.existing() then
			line(t("debugConnect"), "muted")
			location("Server.new    → InkDebugger.attach(server)")
			location("Server.group  → InkDebugger.attachGroup(group)")
			divider()
		end
		line(t("debugExplorer"))
		location(Controls.location(handler) .. " > Debug")
		divider()
		line(t("debugPanel"), "text", true)
		line(t("debugScope"), "muted")
		local modes = UI.row(content, "Modes", px(0, y + 4), px(CONTENT, 38))
		y += 48
		local function selectMode(value: string)
			selected = value
			for _, child in modes:GetChildren() do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end
			for _, choice in { { "Off", "debugOff" }, { "View", "debugView" }, { "Edit", "edit" } } do
				local key = choice[1]
				local button = UI.button(
					modes,
					key,
					t(choice[2]),
					px(0, 0),
					px(0, 36),
					if key == value then "primary" else nil
				)
				button.Selected = key == value
				UI.fill(button)
				button.Activated:Connect(function()
					selectMode(key)
				end)
			end
			enablePrimary(selected ~= current)
		end
		primary(t("saveAction"), function()
			local ok, reason = Libraries.setDebugMode(handler, current, selected)
			if ok then
				previous()
			else
				problem(reason or "libraryConflict")
			end
		end)
		selectMode(current)
		resize()
	end
	local function reviewRemoval(previous: () -> ())
		disconnect()
		reset(t("removeStarter"), "removal")
		remove.Text = t("removeStarter")
		back = previous
		cancel.Text = t("cancel")
		local review, blocked = Removal.review()
		if not review then
			line(t("removeBlocked"), "warning")
			if blocked then
				location(Controls.location(blocked))
			end
			resize()
			return
		end
		-- Expanding details must never replace the snapshot the user is confirming.
		local function draw(expanded: boolean)
			UI.clear(content)
			y = 0
			line(t("removeReview"))
			line(t("removePrompts"), "warning")
			local details = UI.button(content, "Details", "", px(0, y), px(CONTENT, 34), "flat")
			local arrow = UI.make(
				"Frame",
				details,
				{ Name = "Disclosure", Position = px(0, 6), Size = px(22, 22) }
			)
			Controls.icon(arrow, "expand", "muted")
			arrow.Icon.Rotation = if expanded then 90 else 0
			local caption = t("removeDetails")
			UI.text(
				details,
				"Caption",
				caption,
				px(26, 0),
				px(CONTENT - 26, 34),
				"text",
				Enum.Font.BuilderSansMedium,
				16
			)
			details.Activated:Connect(function()
				run(function()
					draw(not expanded)
				end)
			end)
			y += 36
			if not expanded then
				content.CanvasPosition = Vector2.zero
				resize()
				return
			end
			line(t("linkedStories") .. " (" .. tostring(#review.links) .. ")", "text", true)
			for _, binding in review.links do
				local project = binding.project
				location(if project then Controls.location(project) else binding.id)
			end
			divider()
			line(t("removeKeep"), "muted")
			local platform = workspace:FindFirstChild("InkPlatform")
			if
				platform
				and platform:IsA("Part")
				and platform:GetAttribute("InkStarterPlatform") == true
			then
				line(t("removePlatform"), "muted")
			end
			RemovalTree(content, CONTENT, y, review.roots, function(bottom)
				y = bottom
				resize()
			end)
		end
		draw(false)
		step = function()
			remove.Visible = false
			local ok, problemKey = Removal.apply(review)
			if ok then
				hide()
			else
				reset(t("removeStarter"))
				back = previous
				line(t(problemKey or "removeBlocked"), "warning")
				resize()
			end
		end
		remove.Visible = true
	end

	local function removeLibrary(entry: Libraries.Entry)
		disconnect()
		local action = t("removeLibrary", { name = entry.kind })
		reset(action, "libraryReview")
		back = libraries
		local review, reason, at = LibraryChanges.review(entry)
		if not review then
			line(t(reason or "libraryConflict"), "warning")
			if at then
				location(Controls.location(at))
			end
			if reason == "libraryStarter" and Setup.existing() then
				primary(t("starterSetup") .. "…", overview)
			end
			resize()
			return
		end
		cancel.Text = t("cancel")
		location(Controls.location(entry.root))
		if entry.kind == "InkRoblox" then
			line(t("removeBundled"))
		elseif review.connection then
			line(t("removeDebugger"))
		end
		line(t("checkLibraryScripts", { name = entry.kind }), "muted")
		remove.Text = action
		remove.Visible = true
		step = function()
			local ok, issue = LibraryChanges.remove(review)
			if ok then
				libraries()
			elseif issue == "scriptPrompt" or issue == "scriptDenied" or issue == "starterBusy" then
				problem(issue)
			else
				remove.Visible = false
				problem(issue or "placeFailed")
			end
		end
		resize()
	end

	local function reviewLibrary(kind: string, entry: Libraries.Entry?)
		local action = t(if entry then "update" else "install")
		reset(kind .. " / " .. action, "libraryReview")
		cancel.Text = t("cancel")
		back = libraries
		if entry then
			line(
				t(
					"updateVersion",
					{ name = kind, from = assert(entry.version), to = Libraries.latest }
				),
				"text",
				true
			)
		else
			component(kind, Libraries.latest)
			y += 40
		end
		location(
			if entry
				then Controls.location(entry.root)
				else Libraries.destination(kind).Name .. " > " .. kind
		)
		local connection = if kind == "InkDebugger" and not entry
			then LibraryChanges.connection(nil)
			else nil
		if kind == "InkDebugger" then
			line(t("debugTool"), "muted")
			if connection then
				line(t("connectDebugger"))
			elseif not entry then
				line(t("debugConnect"), "text")
				location("Server.new    → InkDebugger.attach(server)")
				location("Server.group  → InkDebugger.attachGroup(group)")
			end
		elseif kind == "InkRoblox" then
			line(
				if entry then t("paired", { version = Libraries.latest }) else t("bundled"),
				"muted"
			)
		end
		divider()
		if entry and entry.state == "unmanaged" then
			line(t("adoptLib"), "warning")
		end
		if not entry or entry.state == "unmanaged" then
			line(t("externalHint"), "muted")
		end
		line(t("scriptHint"), "muted")
		primary(action, function()
			local ok, reason
			if entry then
				ok, reason = Libraries.update(entry, entry.state == "unmanaged")
			else
				ok, reason = LibraryChanges.install(kind, connection)
			end
			if ok then
				libraries()
			else
				problem(reason or "placeFailed")
			end
		end)
		resize()
	end

	local function repair(entry: Libraries.Entry)
		reset(t("repair") .. " / " .. entry.kind, "libraryReview")
		back = libraries
		cancel.Text = t("cancel")
		location(Controls.location(entry.root))
		line(t("restoreHint"), "warning")
		line(t("scriptHint"), "muted")
		line(t("externalHint"), "muted")
		primary(t("repair"), function()
			local ok, reason = Libraries.repair(entry)
			if ok then
				libraries()
			else
				problem(reason or "placeFailed")
			end
		end)
		resize()
	end

	function libraries()
		reset(t("manageLibraries"), "libraries")
		local entries = Libraries.scan()
		observe(entries)
		local function row(kind: string, entry: Libraries.Entry?)
			component(kind, if entry then entry.version else nil)
			local actionKey: string? = nil
			if not entry then
				actionKey = "install"
			elseif not entry.bundled and entry.state ~= "external" then
				if entry.repairable then
					actionKey = "repair"
				elseif Libraries.canUpdate(entry) then
					actionKey = "update"
				elseif
					kind == "InkDebugger"
					and entry.state == "managed"
					and Libraries.debugMode(entry.root)
				then
					actionKey = "settings"
				end
			end
			local removable = entry and LibraryChanges.canRemove(entry)
			if removable and entry then
				local button = Controls.button(
					root,
					content,
					"delete",
					px(CONTENT - 34, y),
					34,
					nil,
					t("removeLibrary", { name = kind })
				)
				button.Name = "Remove" .. kind
				button.Activated:Connect(function()
					run(function()
						removeLibrary(entry)
					end)
				end)
			end
			if actionKey then
				local action = UI.fit(content, kind, t(actionKey), 34)
				action.AnchorPoint = Vector2.new(1, 0)
				action.Position = px(if removable then CONTENT - 42 else CONTENT, y)
				action.Activated:Connect(function()
					run(function()
						if entry and actionKey == "settings" then
							debugSettings(entry.root, true)
						elseif entry and actionKey == "repair" then
							repair(entry)
						else
							reviewLibrary(kind, entry)
						end
					end)
				end)
			end
			y += 40
			if entry then
				local state = states[entry.state]
				if entry.bundled and state.role ~= "warning" then
					state = states.bundled
				end
				local caption = if state == states.external and entry.manager
					then t("managedBy", { manager = entry.manager })
					else t(state.key, { manager = "InkStudio" })
				local status = UI.text(
					content,
					"LibraryStatus",
					caption,
					px(0, 0),
					px(0, 0),
					state.role,
					Enum.Font.BuilderSansMedium
				)
				status.TextTruncate = Enum.TextTruncate.None
				y = Controls.wrap(status, 0, y, CONTENT) + 6
				location(Controls.location(entry.root))
				if removable and kind == "InkRoblox" then
					if Setup.existing() then
						line(t("libraryStarter"), "muted")
					elseif Setup.isFerry() then
						line(t("libraryFerry"), "muted")
					end
				end
				if kind == "InkDebugger" and actionKey == "settings" then
					local mode = entry.root:GetAttribute("InkDebug")
					line(
						t("debugMode", {
							mode = t(
								if mode == "Off"
									then "debugOff"
									elseif mode == "View" then "debugView"
									else "edit"
							),
						}),
						"muted"
					)
				end
				local issue = entry.health and (entry.health.conflict or entry.health.missing)
				if issue then
					location(issue, nil, "warning")
				elseif Libraries.needsInteraction(entry) then
					line(t("missingInteraction"), "error")
				end
				if entry.bundled and state.role == "warning" then
					line(t("updatesWith"), "text")
				elseif entry.state == "modified" or entry.state == "unknown" then
					line(t("customHint"), "muted")
				end
			elseif kind == "InkDebugger" then
				line(t("debugTool"), "muted")
			elseif kind == "InkRoblox" then
				line(t("bundled"), "muted")
			end
			divider()
		end
		line(t("externalHint"), "muted")
		divider()
		for _, kind in Libraries.kinds do
			local found = false
			for _, entry in entries do
				if entry.kind == kind then
					row(kind, entry)
					found = true
				end
			end
			if not found then
				row(kind, nil)
			end
		end
		component("InkStudio", tostring(script.Parent:GetAttribute("InkVersion")))
		y += 40
		line(t("editorUpdate"), "muted")
		resize()
		content.CanvasPosition = libraryScroll
	end

	local function tour(npc: Model, story: Folder, finish: () -> ())
		local function page(index: number)
			reset(t("tutorial"), "tour")
			cancel.Text = t("skipSetup")
			back = finish
			local function go(target: number)
				if shield.Visible and not busy then
					run(function()
						page(target)
					end)
				end
			end
			y = Tour.render(content, CONTENT, index, npc, story, go)
			if index > 1 then
				link(t("back"), function()
					page(index - 1)
				end)
			end
			if index < 3 then
				primary(t("tourNext"), function()
					page(index + 1)
				end)
			else
				cancel.Visible = false
				primary(t("tourDone"), finish)
			end
			resize()
		end
		page(1)
	end

	local function added(story: Folder, model: Model?)
		local function finish()
			if not story:IsDescendantOf(game:GetService("ServerStorage")) then
				setup()
				return
			end
			hide()
			openFolder(story)
		end
		if model then
			Selection:Set({ model })
			tour(model, story, finish)
		else
			finish()
		end
	end

	local function blockedStarter(plan: Setup.Plan, reason: string)
		local box = UI.frame(content, "StarterBlock", px(0, y + 16), px(CONTENT, 0), "button")
		box.BackgroundTransparency = 0.45
		UI.frame(box, "Edge", px(0, 0), UDim2.new(0, 3, 1, 0), "error")
		local width = CONTENT - 32
		local function row(
			name: string,
			text: string,
			at: number,
			role: string,
			font: Enum.Font,
			rich: boolean
		): number
			local label = UI.text(box, name, text, px(0, 0), px(0, 0), role, font)
			label.RichText = rich
			label.TextTruncate = Enum.TextTruncate.None
			return Controls.wrap(label, 16, at, width)
		end
		local bottom =
			row("Issue", t("starterBlocked"), 12, "error", Enum.Font.BuilderSansBold, false)
		local message = t(reason, {
			installed = Controls.escape(plan.installedVersion or ""),
			required = Controls.escape(plan.libraryVersion),
			libraries = Controls.projectPath("manageLibraries"),
		})
		bottom = row("Reason", message, bottom + 6, "text", Enum.Font.BuilderSans, true)
		local conflict = plan.conflictAt
		if conflict or reason == "starterLocation" then
			local path = if conflict
				then Controls.location(conflict)
				else game:GetService("ReplicatedStorage").Name .. " > InkRoblox"
			bottom = row("Location", path, bottom + 6, "muted", Enum.Font.RobotoMono, false)
		end
		box.Size = px(CONTENT, bottom + 12)
		y = box.Position.Y.Offset + box.Size.Y.Offset + 8
		accept.Text = t("starterAction")
		enablePrimary(false)
		accept.Visible = true
		resize()
	end

	local showLinks: (Script) -> ()
	local chooseStory: (Script) -> ()
	local function reviewLink(handler: Script, project: Folder)
		disconnect()
		reset(t("linkStory"), "link")
		cancel.Text, back = t("back"), function()
			chooseStory(handler)
		end
		line(t("project"), "text", true)
		location(Controls.location(project))
		divider()
		local prompt = Links.selection()
		line(t("linkTarget"))
		if prompt then
			location(Controls.location(prompt))
		end
		local id, reason = Links.check(handler, project, prompt)
		primary(t(if prompt then "linkStory" else "addNoob"), function()
			if not id or Links.selection() ~= prompt then
				reviewLink(handler, project)
				return
			end
			local failure = Links.add(handler, project, prompt, id)
			if failure then
				problem(failure)
				return
			end
			showLinks(handler)
		end)
		if reason then
			problem(reason)
		end
		table.insert(
			watching,
			Selection.SelectionChanged:Connect(function()
				if page == "link" and shield.Visible and Links.selection() ~= prompt then
					run(function()
						reviewLink(handler, project)
					end)
				end
			end)
		)
		resize()
	end

	function chooseStory(handler: Script)
		disconnect()
		reset(t("linkStory"), "links")
		cancel.Text, back = t("back"), function()
			showLinks(handler)
		end
		local used: { [Instance]: boolean } = {}
		for _, binding in Links.bindings(handler) do
			if binding.project then
				used[binding.project] = true
			end
		end
		local count = 0
		for _, folder in Storage.projects() do
			if not used[folder] then
				local pick =
					UI.button(content, "Project", folder.Name, px(0, y), px(CONTENT, 40), "flat")
				pick.TextXAlignment = Enum.TextXAlignment.Left
				pick.TextTruncate = Enum.TextTruncate.AtEnd
				local pad = Instance.new("UIPadding", pick)
				pad.PaddingLeft = UDim.new(0, 38)
				local icon = UI.make(
					"Frame",
					pick,
					{ Name = "Folder", Position = px(-30, 10), Size = px(20, 20) }
				)
				Controls.icon(icon, "openProject", "muted")
				Controls.truncated(root, pick, pick)
				pick.Activated:Connect(function()
					run(function()
						reviewLink(handler, folder)
					end)
				end)
				count += 1
				y += 42
			end
		end
		if count == 0 then
			line(t("linkEmpty"), "muted")
		end
		resize()
	end

	local function unlink(handler: Script, binding: Links.Link)
		reset(t("unlinkStory"), "links")
		cancel.Text, back = t("cancel"), function()
			showLinks(handler)
		end
		line(binding.id, "text", true)
		if binding.project then
			location(Controls.location(binding.project))
		end
		if binding.prompt then
			location(Controls.location(binding.prompt))
		end
		divider()
		line(t("linkKeep"))
		primary(t("unlinkStory"), function()
			local failure = Links.remove(handler, binding)
			if failure then
				problem(failure)
			elseif returnToPicker then
				hide()
			else
				showLinks(handler)
			end
		end)
		resize()
	end

	function showLinks(handler: Script)
		disconnect()
		reset(t("linkedStories"), "links")
		cancel.Text, back = t("back"), if returnToPicker then hide else overview
		local plan = Setup.existing()
		if not plan or plan.server ~= handler then
			problem("starterChanged")
			return
		end
		line(t("linkGuide"))
		line(t("linkShared"), "muted")
		local editable = not plan.problem and Links.supported(handler)
		local links = Links.bindings(handler)
		local allowed, active = Links.removable(handler, links)
		if handler:FindFirstChild("StoryLinks") then
			location(Controls.location(handler) .. " > StoryLinks")
		end
		local function item(binding: Links.Link)
			local project, target = binding.project, binding.actor or binding.prompt
			divider()
			line(binding.id, "text", true)
			if project then
				location(Controls.location(project))
			end
			if target then
				location(Controls.location(target))
			end
			if
				not project
				or not target
				or Storage.locate(project) ~= project
				or not target:IsDescendantOf(workspace)
			then
				line(t("starterLinks"), "warning")
			elseif editable and not active[binding.source] then
				line(t("linkBroken"), "warning")
			end
			local actions = UI.row(content, "Actions", px(0, y), px(CONTENT, 34))
			if project and project:IsA("Folder") and Storage.locate(project) == project then
				local open = UI.fit(actions, "Open", t("openProject"), 34)
				open.Activated:Connect(function()
					run(function()
						if Storage.locate(project) ~= project then
							showLinks(handler)
							return
						end
						returnToPicker = nil
						hide()
						openFolder(project)
					end)
				end)
			end
			if target and target:IsDescendantOf(workspace) then
				local selectTarget = UI.fit(actions, "Select", t("selectNpc"), 34, "flat")
				selectTarget.Activated:Connect(function()
					if target:IsDescendantOf(workspace) then
						Selection:Set({ target })
					end
				end)
			end
			if editable then
				UI.fill(UI.make("Frame", actions, { Name = "Space" }))
				local button = UI.fit(actions, "Unlink", t("unlinkStory") .. "…", 34, "flat")
				if allowed[binding.source] then
					button.Activated:Connect(function()
						run(function()
							unlink(handler, binding)
						end)
					end)
				else
					button.Interactable, button.Active, button.Selectable = false, false, false
					UI.paint(button, "TextColor3", "dim")
				end
			end
			y += 38
		end
		local blocked = false
		for _, binding in links do
			item(binding)
			blocked = blocked or not allowed[binding.source]
		end
		if editable and blocked then
			line(t("linkRequired"), "muted")
			link(t("removeStarter") .. "…", function()
				reviewRemoval(function()
					showLinks(handler)
				end)
			end)
		end
		primary(t("linkStory") .. "…", function()
			chooseStory(handler)
		end)
		if not editable or plan.problem then
			enablePrimary(false)
			line(t("linkUnavailable"), "warning")
		end
		resize()
	end

	local function inspectSetup(): Setup.Plan
		local existing = Setup.existing()
		if existing then
			disconnect()
			return existing
		end
		local entries = Libraries.scan()
		observe(entries)
		return Setup.inspect(entries)
	end

	function setup(review: Setup.Plan?)
		local plan = review or inspectSetup()
		reset(
			if plan.mode == "ferry" or plan.mode == "migrate"
				then "The Last Ferry"
				else t("starterSetup")
		)
		local npc, story = plan.npc, plan.story
		if plan.mode == "new" then
			character(content, 0)
			line(t("starterTitle"), "text", true, 160)
			line(
				(string.gsub(t("starterBody"), "Hello", plan.storyName or "Hello")),
				"muted",
				false,
				160
			)
			if plan.problem then
				y = math.max(y, 152)
				blockedStarter(plan, plan.problem)
				return
			end
			local additions = {}
			if not plan.library then
				table.insert(additions, "InkRoblox")
			end
			if not plan.debugger and not plan.skipDebugger then
				table.insert(additions, "InkDebugger")
			end
			if #additions > 0 then
				line(
					t("manageLibraries") .. "  " .. table.concat(additions, ", "),
					"text",
					false,
					160
				)
			end
			y = math.max(y, 152)
			if plan.skipDebugger then
				line(t("debugSkipped"), "muted")
			end
		elseif plan.mode == "existing" then
			if plan.problem == "rootFolder" then
				problem(plan.problem)
				return
			end
			link(t("removeStarter") .. "…", function()
				reviewRemoval(overview)
			end)
			if npc then
				character(content, 0)
				line(t("linkedCharacter"), "text", true, 160)
				location(Controls.location(npc), 160)
				if not plan.problem then
					local selectNpc = UI.fit(content, "SelectNPC", t("selectNpc"), 36)
					selectNpc.Position = px(160, y + 4)
					selectNpc.Activated:Connect(function()
						run(function()
							if not npc:IsDescendantOf(workspace) then
								setup()
								return
							end
							Selection:Set({ npc })
						end)
					end)
					y += 40
				end
				y = math.max(y, 152)
				divider()
			end
			if story then
				local folder = UI.make(
					"Frame",
					content,
					{ Name = "Folder", Position = px(0, y + 1), Size = px(20, UI.fontSize(18)) }
				)
				Controls.icon(folder, "openProject", "muted")
				local handler = plan.server
				local start = y
				line(t("project"), "text", true, 28)
				if handler and not plan.problem then
					local manage =
						UI.fit(content, "LinkedStories", t("linkedStories") .. "…", 34, "flat")
					manage.AnchorPoint = Vector2.new(1, 0)
					manage.Position = px(CONTENT, start - 4)
					manage.Activated:Connect(function()
						run(function()
							showLinks(handler)
						end)
					end)
					y = math.max(y, start + 34)
				end
				location(Controls.location(story))
			end
			local handler = plan.server
			if plan.detached and handler and not plan.problem then
				line(t("linkedStories"), "text", true)
				for _, binding in Links.list(handler) do
					line(binding.id)
					if binding.project then
						location(Controls.location(binding.project))
					end
				end
				primary(t("linkedStories") .. "…", function()
					showLinks(handler)
				end)
			end
			local debugAvailable = handler and Setup.debugger(handler)
			if plan.problem == "setupConflict" then
				line(t("starterLinks"), "muted")
			elseif not plan.problem then
				line(t("placeGuide"), "muted")
			end
			if (npc and story and not plan.problem) or debugAvailable then
				local tools = UI.row(content, "Tools", px(0, y), px(CONTENT, 34))
				if npc and story and not plan.problem then
					local help = UI.fit(tools, "Tutorial", t("tutorial"), 34, "flat")
					help.Activated:Connect(function()
						run(function()
							tour(npc, story, overview)
						end)
					end)
				end
				if debugAvailable then
					local debugButton = UI.fit(tools, "Debug", t("debugTitle"), 34, "flat")
					debugButton.Activated:Connect(function()
						run(function()
							debugSettings(debugAvailable)
						end)
					end)
				end
				y += 36
			end
		elseif story then
			line(t("project"), "text", true)
			location(Controls.location(story))
		else
			line(t("migrateTitle"), "text", true)
			line(t("migrateBody"), "muted")
		end
		if plan.mode == "existing" and not story then
			resize()
			return
		elseif plan.mode ~= "existing" and plan.problem then
			problem(plan.problem)
			content.CanvasPosition = Vector2.zero
		elseif story then
			primary(t("openProject"), function()
				if not story:IsDescendantOf(game:GetService("ServerStorage")) then
					setup()
					return
				end
				hide()
				openFolder(story)
			end)
		else
			cancel.Text = t("cancel")
			y += 4
			line(t("scriptHint"), "muted")
			primary(
				t(if plan.mode == "migrate" then "migrateAction" else "starterAction"),
				function()
					local folder, model, reason = Setup.apply(ink, plan)
					if not folder then
						if plan.mode == "new" and reason == "setupConflict" then
							local fresh = inspectSetup()
							setup(fresh)
							if fresh.mode == "new" and not fresh.problem then
								problem("starterChanged")
							end
						else
							problem(reason or "setupConflict")
						end
						return
					end
					added(folder, model)
				end
			)
		end
		resize()
	end

	local function open(action: () -> ())
		if shield.Visible or busy then
			return
		end
		reset(t("starterSetup"))
		libraryScroll = Vector2.zero
		shield.Visible = true
		run(action)
	end
	local function show()
		open(overview)
	end
	return {
		show = show,
		manage = function(handler: Script, removing: boolean, resume: () -> ())
			open(function()
				returnToPicker = resume
				local plan = Setup.existing()
				if not plan or plan.server ~= handler then
					hide()
				elseif removing then
					reviewRemoval(hide)
				else
					showLinks(handler)
				end
			end)
		end,
		-- A confirmation belongs to its original snapshot. Return to the list
		-- so the next action always starts with a fresh review.
		refresh = function(changes: PlaceHistory.Changes)
			if not shield.Visible then
				return
			end
			if page == "libraries" or page == "libraryReview" or page == "libraryDebug" then
				if changes.libraries or changes.starter then
					run(libraries)
				end
			elseif page == "links" or page == "link" then
				run(function()
					local plan = Setup.existing()
					if plan and plan.server and not plan.problem then
						showLinks(plan.server)
					else
						overview()
					end
				end)
			elseif
				changes.starter or (page ~= "tour" and (changes.libraries or changes.projects))
			then
				local scroll = if page == "starter" then content.CanvasPosition else Vector2.zero
				run(overview)
				content.CanvasPosition = scroll
			end
		end,
		starterLabel = function()
			return if Setup.isFerry() then "The Last Ferry" else t("starterSetup")
		end,
		showLibraries = function()
			open(libraries)
		end,
		visible = function()
			return shield.Visible
		end,
	}
end
