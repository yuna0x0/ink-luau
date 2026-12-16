--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local Project = require(script.Parent.core.Project)
local Storage = require(script.Parent.Storage)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

-- Inspect a separate set of files until the user confirms the switch.
return function(root: Frame, ink: any, commit: (Project.Files, string) -> string?)
	local shield, panel, title =
		Controls.dialog(root, "Import", Language.text("import"), 584, false)
	local instruction = UI.text(panel, "Instruction", "", UDim2.new(), UDim2.new(), "text")
	local count = UI.text(panel, "Count", "", px(396, 52), px(170, 26), "muted", nil, 15)
	count.TextXAlignment = Enum.TextXAlignment.Right
	local well = UI.frame(panel, "Sources", UDim2.new(), UDim2.new(), "canvas")
	UI.make("UICorner", well, { CornerRadius = UDim.new(0, 5) })
	local list = UI.scroll(well, "Files", px(4, 4), UDim2.new(1, -8, 1, -8))
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local result = UI.text(
		panel,
		"Result",
		"",
		UDim2.new(),
		UDim2.new(),
		"text",
		Enum.Font.BuilderSansMedium,
		15
	)
	local icons: { [string]: Frame } = {}
	for _, role in { "success", "warning", "error" } do
		local icon = UI.make("Frame", panel, { Name = role, Size = px(20, 24) })
		Controls.icon(icon, role, role)
		icons[role] = icon
	end
	local divider = UI.frame(panel, "Divider", UDim2.new(), px(548, 1), "line")
	local current =
		UI.text(panel, "Closing", "", UDim2.new(), px(548, 25), "text", Enum.Font.BuilderSansMedium)
	local warning = UI.text(panel, "Warning", "", UDim2.new(), UDim2.new(), "warning", nil, 15)
	warning.RichText = true
	Controls.truncated(root, result, result)
	Controls.truncated(root, current, current)
	local row = UI.row(panel, "Actions", UDim2.new(0, 18, 1, -50), UDim2.new(1, -36, 0, 32), 10)
	local again = UI.fit(row, "Again", Language.text("reselect"), 32, "flat")
	UI.fill(UI.make("Frame", row, { Name = "Space" }))
	local cancel = UI.fit(row, "Cancel", Language.text("cancel"), 32, "flat")
	local accept = UI.fit(row, "Accept", "", 32, "primary")
	local files: Project.Files? = nil
	local entry = ""
	local selection = false
	local busy = false
	local role = ""

	local function layout()
		local preview = files ~= nil
		local width = if preview then 584 else 484
		local content = width - 36
		local ready = role == "success"
		title.Size = px(if ready then 262 else content, 30)
		again.Visible = preview and not selection
		count.Visible, well.Visible = preview, preview
		instruction.Font = if preview then Enum.Font.BuilderSansMedium else Enum.Font.BuilderSans
		instruction.Text = Language.text(if preview then "entryPrompt" else "importHint")
		local top = Controls.wrap(instruction, 18, 52, if preview then 366 else content)
		if preview then
			count.Position = px(396, 52 + (top - 52 - 26) / 2)
			top = math.max(top, 78) + 8
		end

		-- A successful check fits in the header. Only problems add a line below the files.
		for key, icon in icons do
			icon.Visible = role == key
		end
		local issueHeight = 0
		result.Visible = result.Text ~= ""
		if ready then
			local measured =
				game:GetService("TextService")
					:GetTextSize(result.Text, result.TextSize, result.Font, Vector2.new(1000, 30))
			local length = math.min(252, math.ceil(measured.X) + 4)
			result.TextXAlignment = Enum.TextXAlignment.Right
			result.TextWrapped = false
			result.Position, result.Size = px(width - 18 - length, 12), px(length, 30)
			icons.success.Position = px(width - 18 - length - 23, 15)
		elseif result.Visible then
			result.TextXAlignment = Enum.TextXAlignment.Left
			issueHeight = Controls.wrap(result, 44, 10, content - 26, result.TextSize * 2 + 4)
		end

		-- The picker cannot close a project. Show the warning next to the final action.
		local closing = preview and current.Text ~= ""
		current.Visible, divider.Visible = closing, closing
		warning.Visible = closing and warning.Text ~= ""
		local hintHeight = if warning.Visible then Controls.wrap(warning, 18, 0, content) else 0
		local extra = if closing then 45 + hintHeight else 0
		local height = 0
		if preview then
			local available = math.clamp(root.AbsoluteSize.Y - 24, 336, 520)
			height = math.clamp(
				available - top - issueHeight - extra - 66,
				42,
				list.CanvasSize.Y.Offset + 8
			)
			well.Position, well.Size = px(18, top), px(content, height)
		end
		local y = top + height
		if issueHeight > 0 then
			result.Position = px(44, y + 10)
			icons[role].Position = px(18, y + 9)
			y += issueHeight
		end
		if closing then
			divider.Position = px(18, y + 10)
			current.Position = px(18, y + 18)
			warning.Position = px(18, y + 45)
			y += extra
		end
		panel.Size = px(width, y + 66)
	end
	local function status(text: string, severity: string)
		role, result.Text = severity, text
		UI.paint(result, "TextColor3", severity)
		accept.Text = Language.text(
			if files
				then (if role == "error" then "importAnyway" else "importAction")
				else "selectProjectFiles"
		)
		layout()
	end
	local function close()
		if busy then
			return
		end
		shield.Visible = false
		files, entry = nil, ""
		UI.clear(list)
	end
	local function choose()
		if busy then
			return
		end
		busy = true
		local ok, sources, main = pcall(function(): (Project.Files?, string?)
			if selection then
				return Storage.sources()
			end
			return Storage.import()
		end)
		busy = false
		if not shield.Parent then
			return
		end
		if not ok then
			files, entry = nil, ""
			UI.clear(list)
			selection = false
			status(tostring(sources), "error")
			return
		end
		if not sources or not main then
			return
		end
		files = sources
		local names = {}
		for name in sources do
			if name ~= main then
				table.insert(names, name)
			end
		end
		table.sort(names)
		table.insert(names, 1, main)
		count.Text = Language.text("draftFiles", { count = #names })
		Controls.entryList(root, list, names, main, function(name)
			local candidate = files
			if not name or not candidate or busy then
				return
			end
			entry = name
			local checked, message, severity = pcall(Project.inspect, ink, candidate, entry)
			status(tostring(message), if checked then severity else "error")
		end)
	end

	again.Activated:Connect(choose)
	cancel.Activated:Connect(close)
	accept.Activated:Connect(function()
		if busy then
			return
		end
		local candidate = files
		if not candidate then
			choose()
			return
		end
		busy = true
		local ok, problem = pcall(commit, candidate, entry)
		busy = false
		if ok and not problem then
			close()
		else
			role, result.Text = "error", tostring(problem)
			UI.paint(result, "TextColor3", role)
			layout()
		end
	end)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if shield.Visible and not busy then
			layout()
		end
	end)
	return {
		visible = function()
			return shield.Visible
		end,
		show = function(fromSelection: boolean, closing: string?, notice: string?)
			if shield.Visible then
				return
			end
			selection = fromSelection
			current.Text, warning.Text = closing or "", notice or ""
			status("", "muted")
			shield.Visible = true
			if selection then
				choose()
			end
		end,
	}
end
