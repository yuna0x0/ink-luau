--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local TabInput = require(script.Parent.TabInput)
local Navigation = require(script.Parent.core.Navigation)
local Editor = require(script.Parent.core.Editor)
local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local UI = require(script.Parent.UI)
local Welcome = require(script.Parent.Welcome)
local px = UDim2.fromOffset

type Actions = {
	projectActions: { Controls.Item },
	showSetup: () -> (),
	watchSetup: (boolean) -> boolean,
	open: (string) -> (),
	close: (string) -> (),
	move: (string, number) -> (),
	linked: () -> boolean,
	saveFile: (string) -> (),
	canDiscard: (string?) -> boolean,
	discard: (string?) -> (),
	renameProject: () -> (),
	closeProject: () -> (),
	changed: (string) -> boolean,
	remove: (string) -> (),
	main: (string) -> (),
	editFile: (string?) -> (),
	jump: (number) -> (),
	closeOthers: (string) -> (),
	closeAll: () -> (),
}

return function(
	root: Frame,
	left: Frame,
	right: Frame,
	toggleFiles: TextButton,
	togglePreview: TextButton,
	popup: any,
	callbacks: Actions
)
	local function star(parent: Instance, pos: UDim2, visible: boolean): TextLabel
		local mark = UI.text(
			parent,
			"Modified",
			"*",
			pos,
			px(13, 26),
			"warning",
			Enum.Font.BuilderSansBold,
			18
		)
		mark.Visible = visible
		mark.ZIndex = 3
		return mark
	end
	local side = UI.frame(root, "Explorer", px(0, 50), UDim2.new(0, 190, 1, -85), "panel")
	local projectTitle = UI.button(side, "Project", "", px(6, 4), UDim2.new(1, -48, 0, 32), "flat")
	projectTitle.TextTruncate = Enum.TextTruncate.AtEnd
	projectTitle.TextXAlignment = Enum.TextXAlignment.Left
	local titlePadding = UI.make(
		"UIPadding",
		projectTitle,
		{ PaddingLeft = UDim.new(0, 30), PaddingRight = UDim.new(0, 4) }
	)
	local projectStar = star(projectTitle, px(0, 3), false)
	projectTitle:GetPropertyChangedSignal("TextBounds"):Connect(function()
		projectStar.Position = px(projectTitle.TextBounds.X + 5, 3)
	end)
	local folder = UI.make(
		"Frame",
		side,
		{ Name = "Folder", Position = px(9, 7), Size = px(22, 26), ZIndex = 2 }
	)
	Controls.icon(folder, "openProject", "muted")
	local function discardAll(): Controls.Item
		return {
			key = "discardAll",
			disabled = not callbacks.canDiscard(nil),
			action = function()
				callbacks.discard(nil)
			end,
		}
	end
	local function projectMenu()
		local items: { Controls.Item } = {
			{ key = "renameProject", action = callbacks.renameProject },
			{ key = "closeProject", action = callbacks.closeProject },
		}
		-- A deletion or a different main file can leave the file count at zero.
		local item = discardAll()
		if not item.disabled then
			item.section = true
			table.insert(items, item)
		end
		popup.show(projectTitle.AbsolutePosition + Vector2.new(0, 34), items, 284)
	end
	projectTitle.Activated:Connect(projectMenu)
	projectTitle.MouseButton2Click:Connect(projectMenu)
	local add = Controls.button(root, side, "add", UDim2.new(1, -35, 0, 6), 28)
	local modified = UI.button(side, "Modified", "", UDim2.new(), px(0, 27), "flat")
	UI.paint(modified, "TextColor3", "warning")
	modified.Visible = false
	Controls.hint(root, modified, Language.text("filterChanges"))
	modified.MouseButton2Click:Connect(function()
		popup.show(modified.AbsolutePosition + Vector2.new(0, modified.AbsoluteSize.Y + 3), {
			discardAll(),
		}, 284)
	end)
	Controls.truncated(root, projectTitle, projectTitle)
	local filter = Controls.field(side, "filter", px(9, 41), UDim2.new(1, -18, 0, 27))
	local list = UI.scroll(side, "List", px(0, 76), UDim2.new(1, 0, 1, -76))
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local tabs = UI.frame(left, "FileBar", px(0, 0), UDim2.new(1, 0, 0, 40), "panel")
	local row = UI.row(tabs, "Row", px(0, 0), UDim2.fromScale(1, 1))
	local filesBar = UI.scroll(row, "Files", px(0, 0), UDim2.fromScale(0, 1))
	UI.fill(filesBar)
	filesBar.ScrollingDirection = Enum.ScrollingDirection.X
	filesBar.ScrollBarThickness = 3
	local tabInput = TabInput(root, filesBar, callbacks.open, callbacks.move, callbacks.close)
	local tabCount = 0
	local function newFile()
		callbacks.editFile(nil)
	end
	local welcome = Welcome(left, callbacks.projectActions, {
		{ key = "add", action = newFile },
	}, callbacks.showSetup)
	local hasProject = false
	local filesVisible, previewVisible = true, true
	local compact: boolean? = nil
	local function resize()
		local width = root.AbsoluteSize.X
		if width < 1 then
			return
		end
		if not hasProject then
			side.Visible, right.Visible = false, false
			left.Position = px(0, 50)
			left.Size = UDim2.new(1, 0, 1, -50)
			return
		end
		local narrow = width < 870
		if narrow ~= compact then
			compact = narrow
			if narrow and filesVisible then
				previewVisible = false
			elseif not narrow then
				previewVisible = true
			end
		end
		local sideWidth = if filesVisible
			then math.clamp(math.floor(width * 0.21), 196, 260) + math.max(0, UI.fontSize(16) - 16) * 7
			else 0
		local playWidth = if previewVisible
			then math.max(272, math.floor(width * (if filesVisible then 0.31 else 0.39)))
			else 0
		side.Visible = filesVisible
		side.Size = UDim2.new(0, math.max(195, sideWidth - 1), 1, -85)
		left.Position = px(sideWidth, 50)
		left.Size = UDim2.new(1, -sideWidth - playWidth, 1, -85)
		right.Visible = previewVisible
		right.Position = UDim2.new(1, -playWidth + 1, 0, 50)
		right.Size = UDim2.new(0, math.max(271, playWidth - 1), 1, -85)
		for b, visible in { [toggleFiles] = filesVisible, [togglePreview] = previewVisible } do
			Controls.tint(b, if visible then "accent" else "dim")
		end
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	toggleFiles.Activated:Connect(function()
		filesVisible = not filesVisible
		if compact and filesVisible then
			previewVisible = false
		end
		resize()
	end)
	togglePreview.Activated:Connect(function()
		previewVisible = not previewVisible
		if compact and previewVisible then
			filesVisible = false
		end
		resize()
	end)
	resize()

	add.Activated:Connect(newFile)

	local active, main = "", ""
	local names: { string } = {}
	local function bind(button: TextButton, file: string, tab: boolean)
		button.TextTruncate = Enum.TextTruncate.AtEnd
		button.TextXAlignment = Enum.TextXAlignment.Left
		if not tab then
			button.Activated:Connect(function()
				callbacks.open(file)
			end)
		end
		button.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton2 then
				return
			end
			local x, y = input.Position.X, input.Position.Y
			local items: { Controls.Item }
			if tab then
				items = {
					{
						key = "close",
						section = callbacks.linked(),
						action = function()
							callbacks.close(file)
						end,
					},
					{
						key = "closeOthers",
						disabled = tabCount <= 1,
						action = function()
							callbacks.closeOthers(file)
						end,
					},
					{ key = "closeAll", action = callbacks.closeAll },
				}
			else
				items = {
					{
						key = "open",
						action = function()
							callbacks.open(file)
						end,
					},
					{
						key = "rename",
						action = function()
							callbacks.editFile(file)
						end,
					},
				}
				if file ~= main then
					table.insert(items, {
						key = "setMain",
						action = function()
							callbacks.main(file)
						end,
					})
				end
				if callbacks.canDiscard(file) then
					table.insert(items, 2, {
						key = "discardFile",
						action = function()
							callbacks.discard(file)
						end,
					})
				end
				table.insert(items, {
					key = "delete",
					section = true,
					action = function()
						callbacks.remove(file)
					end,
				})
			end
			if callbacks.linked() then
				table.insert(items, if tab then 1 else 2, {
					key = "saveFile",
					disabled = not callbacks.changed(file),
					action = function()
						callbacks.saveFile(file)
					end,
				})
			end
			popup.show(Vector2.new(x, y), items, 284)
		end)
	end
	local outline = UI.frame(side, "Outline", px(0, 0), UDim2.fromScale(1, 0), "panel")
	UI.frame(outline, "Divider", px(0, 0), UDim2.new(1, 0, 0, 1), "line")
	local toggle = UI.button(
		outline,
		"Heading",
		Language.text("outline"),
		px(5, 4),
		UDim2.new(1, -10, 0, 26),
		"flat"
	)
	toggle.TextXAlignment = Enum.TextXAlignment.Left
	UI.paint(toggle, "TextColor3", "muted")
	local arrow =
		UI.make("Frame", toggle, { Name = "Chevron", Position = px(4, 4), Size = px(18, 18) })
	Controls.icon(arrow, "expand", "dim")
	UI.make("UIPadding", toggle, { PaddingLeft = UDim.new(0, 24) })
	arrow.Position = px(-23, 4)
	local links = UI.scroll(outline, "List", px(0, 32), UDim2.new(1, 0, 1, -34))
	links.ScrollingDirection = Enum.ScrollingDirection.Y
	local collapsed = false
	local sections: { Navigation.Section } = {}
	local buttons: { TextButton } = {}
	local currentLine = 1
	local highlighted = 0
	local function layoutOutline()
		local enabled = #sections > 0 and filter.Text == ""
		outline.Visible = enabled
		local height = if not enabled
			then 0
			elseif collapsed then 32
			else math.min(
				38 + #sections * 30,
				math.max(70, math.floor(side.AbsoluteSize.Y * 0.47))
			)
		list.Size = UDim2.new(1, 0, 1, -76 - height)
		outline.Position = UDim2.new(0, 0, 1, -height)
		outline.Size = UDim2.new(1, 0, 0, height)
		arrow.Rotation = if collapsed then 0 else 90
		links.Visible = not collapsed
	end
	local function highlightSection(line: number)
		currentLine = line
		local index = 0
		for i, section in sections do
			if section.line > line then
				break
			end
			index = i
		end
		if index == highlighted then
			return
		end
		if buttons[highlighted] then
			UI.paint(buttons[highlighted], "TextColor3", "text")
		end
		highlighted = index
		if buttons[index] then
			UI.paint(buttons[index], "TextColor3", "accent")
		end
	end
	local function outlineFor(doc: Editor.Document?)
		local data = if doc then Navigation.outline(doc) else {}
		if #data == #sections then
			local equal = true
			for i, item in data do
				local prev = sections[i]
				if item.line ~= prev.line or item.kind ~= prev.kind or item.name ~= prev.name then
					equal = false
					break
				end
			end
			if equal then
				return
			end
		end
		sections = data
		UI.clear(links)
		highlighted = 0
		table.clear(buttons)
		for i, section in data do
			local indent = if section.kind == "Stitch" then 29 else 10
			local b = UI.button(
				links,
				"Symbol",
				section.name,
				px(4, (i - 1) * 30),
				UDim2.new(1, -13, 0, 27),
				"flat"
			)
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.TextTruncate = Enum.TextTruncate.AtEnd
			UI.make(
				"UIPadding",
				b,
				{ PaddingLeft = UDim.new(0, indent + 24), PaddingRight = UDim.new(0, 8) }
			)
			local symbol = UI.make("Frame", b, {
				Name = "Kind",
				Position = px(-24, 0),
				Size = px(20, 25),
			})
			local link = section.kind == "Knot" or section.kind == "Stitch"
			Controls.icon(symbol, if link then "link" else "braces", "muted")
			if section.kind == "Stitch" then
				UI.make("UIScale", symbol.Icon, { Scale = 0.8 })
			end
			b.Activated:Connect(function()
				callbacks.jump(section.line)
			end)
			buttons[i] = b
		end
		links.CanvasSize = px(0, #sections * 30)
		layoutOutline()
		highlightSection(currentLine)
	end
	outline.Visible = false
	toggle.Activated:Connect(function()
		collapsed = not collapsed
		layoutOutline()
	end)
	side:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutOutline)
	local matches: { string } = {}
	local indicators: { [string]: TextLabel } = {}
	local tabStars: { [string]: TextLabel } = {}
	-- Studio can use the same color for a button and the selected line.
	local function highlight(item: Frame, over: boolean)
		item.BackgroundTransparency = if over then 0.45 else 1
	end
	local function countChanges()
		local count = 0
		for _, file in names do
			if callbacks.changed(file) then
				count += 1
			end
		end
		modified.Text = "* " .. count
		modified.Visible = count > 0 or filter.Text == "*"
		local width = 0
		if modified.Visible then
			width = math.ceil(
				game:GetService("TextService"):GetTextSize(
					modified.Text,
					UI.fontSize(16),
					Enum.Font.BuilderSansMedium,
					Vector2.new(500, 27)
				).X
			) + 16
			modified.Size = px(width, 27)
			modified.Position = UDim2.new(1, -9 - width, 0, 41)
		end
		filter.Size = UDim2.new(1, if modified.Visible then -24 - width else -18, 0, 27)
		modified.Selected = filter.Text == "*"
	end
	local function drawList(reveal: boolean)
		table.clear(indicators)
		countChanges()
		layoutOutline()
		UI.clear(list)
		table.clear(matches)
		local needle = string.lower(filter.Text)
		local selected: number? = nil
		for _, file in names do
			if
				not (
					if needle == "*"
						then callbacks.changed(file)
						else string.find(string.lower(file), needle, 1, true) ~= nil
				)
			then
				continue
			end
			local y = #matches * 32
			table.insert(matches, file)
			local item = UI.frame(
				list,
				"Row",
				px(0, y),
				UDim2.new(1, -6, 0, 32),
				if file == active then "currentLine" else "button"
			)
			if file == active then
				selected = y
				UI.frame(item, "Selected", px(0, 2), px(2, 28), "accent")
			end
			local mark = UI.make(
				"Frame",
				item,
				{ Name = "Document", Position = px(10, 4), Size = px(20, 24) }
			)
			Controls.icon(mark, "book", if file == active then "accent" else "muted")
			local button = UI.button(item, "File", file, px(0, 0), UDim2.new(1, -62, 1, 0), "row")
			UI.make(
				"UIPadding",
				button,
				{ PaddingLeft = UDim.new(0, 37), PaddingRight = UDim.new(0, 18) }
			)
			mark.ZIndex = 2
			UI.paint(button, "TextColor3", if file == active then "accent" else "text")
			bind(button, file, false)
			Controls.truncated(root, button, button)
			local icons = UI.make("Frame", item, {
				Name = "Actions",
				Size = px(56, 32),
				Position = UDim2.new(1, -60, 0, 0),
				Visible = false,
				ZIndex = 3,
			})
			local badge: TextLabel? = nil
			local badgeWidth = 0
			if file == main then
				local label = Language.text("main")
				badgeWidth = math.min(
					82,
					math.ceil(
						game:GetService("TextService"):GetTextSize(
							label,
							UI.fontSize(14),
							Enum.Font.BuilderSansMedium,
							Vector2.new(500, 20)
						).X
					) + 8
				)
				local tag = UI.text(
					item,
					"Main",
					label,
					UDim2.new(1, -badgeWidth - 5, 0, 6),
					px(badgeWidth, 20),
					"success",
					Enum.Font.BuilderSansMedium,
					14
				)
				tag.TextXAlignment = Enum.TextXAlignment.Center
				tag.ZIndex = 2
				badge = tag
			end
			Controls.button(root, icons, "rename", px(0, 3), 26).Activated:Connect(function()
				callbacks.editFile(file)
			end)
			Controls.button(root, icons, "delete", px(30, 3), 26).Activated:Connect(function()
				callbacks.remove(file)
			end)
			local indicator = star(item, px(0, 4), callbacks.changed(file))
			indicators[file] = indicator
			local function hover(visible: boolean)
				if file ~= active then
					highlight(item, visible)
				end
				icons.Visible = visible
				if badge then
					badge.Visible = not visible
				end
				local inset = if visible then 62 else 6 + badgeWidth
				button.Size = UDim2.new(1, -inset, 1, 0)
				indicator.Position = UDim2.new(1, -inset - 14, 0, 5)
			end
			hover(false)
			UI.hover(item, hover)
		end
		list.CanvasSize = px(0, #matches * 32)
		if selected and reveal then
			local size = math.max(32, list.AbsoluteWindowSize.Y)
			list.CanvasPosition = Vector2.new(
				0,
				math.max(0, math.clamp(list.CanvasPosition.Y, selected + 32 - size, selected))
			)
		end
	end
	modified.Activated:Connect(function()
		filter.Text = if filter.Text == "*" then "" else "*"
	end)
	filter:GetPropertyChangedSignal("Text"):Connect(function()
		list.CanvasPosition = Vector2.zero
		drawList(false)
	end)
	filter.FocusLost:Connect(function(enter, input)
		if enter and matches[1] then
			callbacks.open(matches[1])
		elseif input and input.KeyCode == Enum.KeyCode.Escape then
			filter.Text = ""
		end
	end)
	local function drawTabs(open: { string }, reveal: boolean)
		tabInput.cancel()
		tabCount = #open
		table.clear(tabStars)
		UI.clear(filesBar)
		local x = 0
		local selected, width = 0, 0
		local widths: { number } = {}
		for index, file in open do
			local w = math.clamp(
				game:GetService("TextService"):GetTextSize(
					file,
					UI.fontSize(16),
					Enum.Font.BuilderSansMedium,
					Vector2.new(600, 32)
				).X + 96,
				108,
				270
			)
			widths[index] = w
			local item = UI.frame(
				filesBar,
				"Tab",
				px(x, 0),
				px(w - 1, 39),
				if file == active then "canvas" else "button"
			)
			if file ~= active then
				highlight(item, false)
				UI.hover(item, function(over)
					highlight(item, over)
				end)
			end
			local button = UI.button(item, "File", "", px(0, 0), px(w - 34, 39), "row")
			local label = UI.text(
				button,
				"Filename",
				file,
				px(38, 0),
				UDim2.new(1, -56, 1, 0),
				if file == active then "text" else "muted",
				Enum.Font.BuilderSansMedium,
				16
			)
			local book = UI.make(
				"Frame",
				item,
				{ Name = "Book", Position = px(10, 8), Size = px(20, 23), ZIndex = 2 }
			)
			Controls.icon(book, "book", if file == active then "accent" else "muted")
			label.TextTruncate = Enum.TextTruncate.AtEnd
			bind(button, file, true)
			tabStars[file] = star(item, px(w - 49, 9), callbacks.changed(file))
			local cross = Controls.button(root, item, "close", px(w - 32, 6), 26)
			tabInput.bind(button, cross, file, index, widths)
			Controls.truncated(root, button, label)
			cross.Activated:Connect(function()
				callbacks.close(file)
			end)
			if file == active then
				selected, width = x, w
				UI.frame(item, "Selected", px(0, 0), px(w - 1, 2), "accent")
			end
			x += w
		end
		filesBar.CanvasSize = px(x, 0)
		if not reveal then
			return
		end
		task.defer(function()
			if not filesBar.Parent then
				return
			end
			local size = math.max(width, filesBar.AbsoluteWindowSize.X)
			filesBar.CanvasPosition = Vector2.new(
				math.max(
					0,
					math.clamp(filesBar.CanvasPosition.X, selected + width - size, selected)
				),
				0
			)
		end)
	end
	local offerSetup = false
	local function showWelcome()
		welcome(active == "", hasProject, not hasProject and offerSetup)
	end
	-- The place is followed only while the screen without a project is shown.
	local function refreshWelcome()
		offerSetup = callbacks.watchSetup(not hasProject)
		showWelcome()
	end
	local function draw(
		files: { [string]: string },
		open: { string },
		current: string,
		entryFile: string
	)
		main, active = entryFile, current
		hasProject = main ~= ""
		resize()
		names = {}
		for file in files do
			table.insert(names, file)
		end
		table.sort(names, function(a: string, b: string)
			if a == main or b == main then
				return a == main and b ~= main
			end
			return a < b
		end)
		tabs.Visible = active ~= ""
		if active == "" then
			if hasProject and not filesVisible then
				filesVisible = true
				if compact then
					previewVisible = false
				end
				resize()
			end
			filter.Text = ""
		end
		refreshWelcome()
		drawList(true)
		drawTabs(open, true)
	end
	return {
		draw = draw,
		refreshWelcome = refreshWelcome,
		offerSetup = function(offer: boolean)
			offerSetup = offer
			showWelcome()
		end,
		title = function(name: string, renamed: boolean)
			projectTitle.Text = name
			titlePadding.PaddingRight = UDim.new(0, if renamed then 18 else 4)
			projectStar.Visible = renamed
		end,
		drawTabs = drawTabs,
		mark = function(file: string)
			local show = callbacks.changed(file)
			if indicators[file] then
				indicators[file].Visible = show
			end
			if tabStars[file] then
				tabStars[file].Visible = show
			end
			if filter.Text == "*" then
				drawList(false)
			else
				countChanges()
			end
		end,
		current = highlightSection,
		outline = outlineFor,
		reset = function()
			filter.Text = ""
			list.CanvasPosition = Vector2.zero
		end,
		resetFilter = function()
			filter.Text = ""
		end,
		finishDiscard = function()
			if filter.Text == "*" and #matches == 0 then
				filter.Text = ""
			end
		end,
	}
end
