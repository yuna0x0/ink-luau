--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local Storage = require(script.Parent.Storage)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

-- Read only folder metadata until a project is opened.
return function(root: Frame, open: (Folder, string?) -> ())
	local shield, panel = Controls.dialog(root, "Projects", Language.text("openProject"), 560, true)
	local filter = Controls.field(panel, "filterProjects", px(18, 52), px(524, 34))
	local list = UI.scroll(panel, "List", px(16, 96), px(528, 212))
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local message = UI.text(panel, "Message", "", px(26, 98), px(508, 160), "muted")
	message.TextWrapped = true
	message.TextXAlignment = Enum.TextXAlignment.Center
	local folders: { Folder } = {}
	local selected: Folder? = nil
	local file: string? = nil
	local function hide()
		shield.Visible = false
	end
	shield:GetPropertyChangedSignal("Visible"):Connect(function()
		if shield.Visible then
			return
		end
		UI.clear(list)
		table.clear(folders)
		selected, file = nil, nil
	end)
	local function draw()
		UI.clear(list)
		local count = 0
		local query = string.lower(filter.Text)
		for _, folder in folders do
			if not string.find(string.lower(folder.Name), query, 1, true) then
				continue
			end
			local row = UI.button(list, "Project", "", px(0, count * 54), px(518, 50), "flat")
			local target = if folder == selected then file else nil
			local slot = UI.make("Frame", row, { Position = px(8, 9), Size = px(28, 32) })
			Controls.icon(slot, "openProject", "muted")
			local nameLabel = UI.text(
				row,
				"ProjectName",
				folder.Name,
				px(44, 0),
				px(250, 50),
				"text",
				Enum.Font.BuilderSansMedium,
				17
			)
			local entry = target or folder:GetAttribute("InkMain")
			local label = UI.text(
				row,
				"File",
				if type(entry) == "string" then entry else Language.text("missingMain"),
				px(302, 0),
				px(204, 50),
				"muted"
			)
			label.TextXAlignment = Enum.TextXAlignment.Right
			Controls.truncated(root, nameLabel, nameLabel)
			Controls.truncated(root, label, label)
			row.Activated:Connect(function()
				hide()
				open(folder, target)
			end)
			count += 1
		end
		local total = math.max(0, count * 54 - 4)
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
			local height = math.min(212, #folders * 54 - 4)
			panel.Size = px(560, 96 + height + 16)
			message.RichText = false
			message.Text = Language.text("noMatches")
			message.TextXAlignment = Enum.TextXAlignment.Center
			message.Position = px(18, 96)
			message.Size = px(524, height)
			list.Size = px(528, height)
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
	local function populate()
		folders = Storage.projects()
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
