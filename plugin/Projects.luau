--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local Links = require(script.Parent.StoryLinks)
local Project = require(script.Parent.core.Project)
local ProjectDialog = require(script.Parent.ProjectDialog)
local Storage = require(script.Parent.Storage)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

type Actions = {
	open: (Folder, string?) -> (),
	current: () -> (Storage.Revision?, string?, boolean),
	confirm: (ProjectDialog.Request) -> (),
	changed: (Folder, string?) -> (),
	manage: (Script, boolean, () -> ()) -> (),
}

-- Keep the list lightweight. Read the saved story only when opening or reviewing it.
return function(root: Frame, actions: Actions)
	local shield, panel = Controls.dialog(root, "Projects", Language.text("openProject"), 560, true)
	local top = 122
	local path = UI.text(panel, "Location", "", px(18, 43), px(524, 25), "muted", nil, 15)
	Controls.truncated(root, path, path)
	local filter = Controls.field(panel, "filterProjects", px(18, top - 44), px(524, 34))
	local list = UI.scroll(panel, "List", px(16, top), px(528, 212))
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local message = UI.text(panel, "Message", "", px(26, 98), px(508, 160), "muted")
	message.TextWrapped = true
	message.TextXAlignment = Enum.TextXAlignment.Center
	local issue = UI.text(panel, "Error", "", px(0, 0), px(0, 0), "error")
	Controls.truncated(root, issue, issue)
	local routes = UI.row(panel, "StarterActions", px(18, 0), px(524, 34), 8)
	local linked = UI.fit(routes, "Links", Language.text("linkedStories") .. "…", 34)
	local remove = UI.fit(routes, "Remove", Language.text("removeStarter") .. "…", 34, "flat")
	local route: Links.Route? = nil
	local blocked: Folder? = nil
	local folders: { Folder } = {}
	local cards: { [Folder]: Frame } = {}
	local outline: UIStroke? = nil
	local function clearRows()
		UI.clear(list)
		table.clear(cards)
		outline = nil
		route, blocked = nil, nil
		routes.Visible = false
	end
	local selected: Folder? = nil
	local file: string? = nil
	local function hide()
		shield.Visible = false
	end
	shield:GetPropertyChangedSignal("Visible"):Connect(function()
		if shield.Visible then
			return
		end
		clearRows()
		table.clear(folders)
		selected, file = nil, nil
	end)
	local step, gap = 66, 6
	local function layout()
		-- Leave whole rows visible at the minimum widget size and grow with the dock.
		local available = math.max(192, root.AbsoluteSize.Y - top - 46)
		local warning = if issue.Visible then issue.Size.Y.Offset + 8 else 0
		if routes.Visible then
			warning += 42
		end
		local rows = math.clamp(math.floor((available - warning + gap) / step), 1, 7)
		local height = math.min(rows, #folders) * step - gap
		panel.Size = px(560, top + height + warning + 16)
		message.Position = px(18, top)
		message.Size = px(524, height)
		list.Size = px(528, height)
		issue.Position = px(18, top + height + 8)
		routes.Position = px(18, top + height + issue.Size.Y.Offset + 16)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if shield.Visible and #folders > 0 then
			layout()
		end
	end)
	local populate: () -> ()
	local function report(folder: Folder, text: string, nextStep: Links.Route?)
		blocked, route = folder, nextStep
		routes.Visible = nextStep ~= nil
		linked.Visible = nextStep ~= nil and nextStep.links
		remove.Visible = nextStep ~= nil and nextStep.removal
		Controls.message(issue, text)
		Controls.wrap(issue, 18, 0, 524, if nextStep then 96 else 136)
		layout()
		if outline then
			outline:Destroy()
			outline = nil
		end
		-- A warning can shrink the list. Find the same folder even if a link reordered it.
		local card = cards[folder]
		if card then
			outline = UI.make("UIStroke", card, {
				Color = "error",
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			})
			local y = card.Position.Y.Offset
			local bottom = y + card.Size.Y.Offset
			list.CanvasPosition =
				Vector2.new(0, math.clamp(list.CanvasPosition.Y, bottom - list.Size.Y.Offset, y))
		end
	end
	-- Leave the picker before opening another dialog. Never retry a deletion automatically.
	local function manage(removing: boolean)
		local folder, target = blocked, route
		if not folder or not target or not shield.Visible then
			return
		end
		local message, current = Links.deletionHint(folder)
		if
			not current
			or current.handler ~= target.handler
			or (if removing then not current.removal else not current.links)
		then
			report(folder, message or Language.text("changed"), current)
			return
		end
		local scroll = list.CanvasPosition
		hide()
		actions.manage(target.handler, removing, function()
			populate()
			list.CanvasPosition = scroll
			shield.Visible = true
		end)
	end
	linked.Activated:Connect(function()
		manage(false)
	end)
	remove.Activated:Connect(function()
		manage(true)
	end)
	local function edit(folder: Folder, listedName: string, deleting: boolean)
		local current, draftName, dirty = actions.current()
		local active = current ~= nil and current.folder == folder
		local nextStep: Links.Route?
		local function hint(saved: Folder): string?
			local message, action = Links.deletionHint(saved)
			nextStep = action
			return message
		end
		local ok, previous =
			pcall(Storage.reviewProject, folder, deleting, if active then current else nil, hint)
		if not ok then
			report(folder, tostring(previous), nextStep)
			return
		end
		if previous.name ~= listedName then
			report(folder, Language.text("changed"))
			return
		end
		local scroll = list.CanvasPosition
		local failure: string? = nil
		local warning = Language.text(if deleting then "deleteProjectHint" else "renameSavedHint")
		if deleting and active and dirty then
			warning ..= " " .. Language.text("keepOpenDraft")
		end
		hide()
		actions.confirm({
			title = Language.text(if deleting then "deleteProject" else "renameProject"),
			body = previous.name,
			warning = warning,
			confirm = Language.text(if deleting then "delete" else "rename"),
			danger = deleting,
			initial = if deleting
				then nil
				else (if active then draftName else nil) or previous.name,
			submit = function(input)
				if deleting then
					-- A new link invalidates the confirmation. Show the next step on the list.
					local removed, problem = pcall(Storage.deleteProject, previous, hint)
					if not removed then
						failure = tostring(problem)
						return nil
					end
					actions.changed(folder, nil)
				else
					local name = Project.trimName(input or "")
					Storage.renameProject(previous, name)
					actions.changed(folder, name)
				end
				return nil
			end,
			closed = function()
				populate()
				list.CanvasPosition = scroll
				if failure and #folders > 0 then
					report(folder, failure, nextStep)
				end
				shield.Visible = true
			end,
		})
	end
	local function projectRow(folder: Folder, y: number, current: boolean)
		local name = folder.Name
		local target = if folder == selected then file else nil
		local card = UI.frame(list, "Project", px(0, y), px(518, step - gap), "canvas")
		cards[folder] = card
		UI.make("UICorner", card, { CornerRadius = UDim.new(0, 5) })
		-- Separate hit areas keep a rename or deletion from also opening the project.
		local open = UI.button(card, "Open", "", px(0, 0), UDim2.new(1, -84, 1, 0), "flat")
		local row = UI.row(open, "Details", px(10, 0), UDim2.new(1, -20, 1, 0), 6)
		local slot = UI.make("Frame", row, { Size = px(24, 32) })
		Controls.icon(slot, "openProject", if current then "accent" else "muted")
		local info = UI.make("Frame", row, { Name = "Info", Size = UDim2.fromScale(0, 1) })
		UI.fill(info)
		local title = UI.text(
			info,
			"ProjectName",
			name,
			px(4, 4),
			UDim2.new(1, -8, 0, 27),
			"text",
			Enum.Font.BuilderSansMedium,
			17
		)
		local entry = target or folder:GetAttribute("InkMain")
		local fileLabel = UI.text(
			info,
			"File",
			if type(entry) == "string" then entry else Language.text("missingMain"),
			px(4, 30),
			UDim2.new(1, -8, 0, 24),
			"muted",
			nil,
			15
		)
		Controls.truncated(root, title, title)
		Controls.truncated(root, fileLabel, fileLabel)
		if current then
			local label = UI.text(
				row,
				"Current",
				Language.text("currentProject"),
				px(0, 0),
				px(0, 32),
				"accent",
				nil,
				15
			)
			label.AutomaticSize = Enum.AutomaticSize.X
		end
		open.Activated:Connect(function()
			hide()
			actions.open(folder, target)
		end)
		Controls.button(root, card, "rename", px(438, 14), 32).Activated:Connect(function()
			edit(folder, name, false)
		end)
		Controls.button(root, card, "delete", px(478, 14), 32, "error").Activated:Connect(function()
			edit(folder, name, true)
		end)
	end
	local function draw()
		clearRows()
		issue.Visible = false
		local current = actions.current()
		local count = 0
		local query = string.lower(filter.Text)
		for _, folder in folders do
			if string.find(string.lower(folder.Name), query, 1, true) then
				projectRow(folder, count * step, current ~= nil and current.folder == folder)
				count += 1
			end
		end
		local total = math.max(0, count * step - gap)
		list.Visible = count > 0
		message.Visible = count == 0
		if #folders == 0 then
			local _, conflict = Storage.root()
			message.RichText = not conflict
			message.Text = if conflict
				then Language.text("rootFolder")
				else Language.text("noProjects", {
					new = Controls.projectPath("new"),
					import = Controls.projectPath("import"),
				})
			message.TextXAlignment = Enum.TextXAlignment.Left
			local bottom = Controls.wrap(message, 18, 48, 524)
			panel.Size = px(560, bottom + 18)
		else
			-- Keep the input still while filtering a longer list.
			message.RichText = false
			message.Text = Language.text("noMatches")
			message.TextXAlignment = Enum.TextXAlignment.Center
			layout()
		end
		list.CanvasSize = px(0, total)
		list.CanvasPosition = Vector2.zero
	end
	filter:GetPropertyChangedSignal("Text"):Connect(function()
		if shield.Visible then
			draw()
		end
	end)
	filter.FocusLost:Connect(function(_, input)
		if input and input.KeyCode == Enum.KeyCode.Escape then
			hide()
		end
	end)
	function populate()
		folders = Storage.projects()
		local location = Storage.root()
		path.Visible = #folders > 0 and location ~= nil
		path.Text = if location then Controls.location(location) else ""
		selected, file = Storage.selected()
		local index = if selected then table.find(folders, selected) else nil
		if index then
			table.insert(folders, 1, table.remove(folders, index) :: Folder)
		end
		filter.Visible = #folders > 0
		draw()
	end
	return {
		refresh = function()
			if shield.Visible then
				local scroll = list.CanvasPosition
				populate()
				list.CanvasPosition = scroll
			end
		end,
		visible = function()
			return shield.Visible
		end,
		show = function()
			filter.Text = ""
			populate()
			shield.Visible = true
		end,
	}
end
