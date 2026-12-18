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
local Recovery = require(script.Parent.Recovery)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

-- Each row represents a complete project, including files without open tabs.
return function(
	root: Frame,
	restore: (Recovery.Snapshot) -> (),
	discard: (Recovery.Snapshot, string) -> (),
	localPlace: boolean
)
	local shield, panel = Controls.dialog(root, "Drafts", Language.text("drafts"), 572, true)
	local note = UI.text(
		panel,
		"Hint",
		Language.text(if localPlace then "sharedDraftHint" else "draftHint"),
		UDim2.new(),
		UDim2.new(),
		"muted"
	)
	local list = UI.scroll(panel, "List", UDim2.new(), UDim2.new())
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	shield:GetPropertyChangedSignal("Visible"):Connect(function()
		if not shield.Visible then
			UI.clear(list)
		end
	end)
	local function show(items: { Recovery.Snapshot })
		UI.clear(list)
		local y = Controls.wrap(note, 18, 46, 536) + 12
		local line = UI.fontSize(15) + 5
		local rowHeight = 3 * line + 18
		local step = rowHeight + 6
		for i, snapshot in items do
			local draft = snapshot.draft
			local count = 0
			for _ in draft.files do
				count += 1
			end
			local entry =
				UI.frame(list, "Draft", px(0, (i - 1) * step), px(532, rowHeight), "canvas")
			UI.make("UICorner", entry, { CornerRadius = UDim.new(0, 5) })
			local row = UI.row(entry, "Actions", px(12, 0), px(508, rowHeight), 8)
			local info = UI.make("Frame", row, { Name = "Info", Size = UDim2.fromScale(0, 1) })
			UI.fill(info)
			local name = Project.title(draft.project)
			local time = os.date("%Y-%m-%d %H:%M:%S", draft.time)
			local title = UI.text(
				info,
				"ProjectName",
				name,
				px(0, 6),
				UDim2.new(1, 0, 0, line + 4),
				"text",
				Enum.Font.BuilderSansBold,
				17
			)
			local main = UI.text(
				info,
				"Entry",
				Language.text("draftMain", { name = draft.main }),
				px(0, line + 10),
				UDim2.new(1, 0, 0, line),
				"muted",
				nil,
				15
			)
			local details =
				UI.row(info, "Details", px(0, 2 * line + 10), UDim2.new(1, 0, 0, line), 16)
			local timestamp =
				UI.text(details, "Time", time, px(0, 0), px(0, line), "muted", nil, 15)
			timestamp.AutomaticSize = Enum.AutomaticSize.X
			local countLabel = UI.text(
				details,
				"FileCount",
				Language.text("draftFiles", { count = count }),
				px(0, 0),
				px(0, line),
				"muted",
				nil,
				15
			)
			UI.fill(countLabel)
			for _, label in { title, main, countLabel } do
				Controls.truncated(root, label, label)
			end
			local open = UI.fit(row, "Restore", Language.text("restore"), 32)
			local trash = Controls.button(root, row, "delete", px(0, 0), 28)
			open.Activated:Connect(function()
				shield.Visible = false
				restore(snapshot)
			end)
			trash.Activated:Connect(function()
				shield.Visible = false
				discard(snapshot, name .. "\n" .. time)
			end)
		end
		local total = math.max(0, #items * step - 6)
		local height = math.min(total, 320 - y)
		list.Position = px(16, y)
		list.Size = px(540, height)
		list.CanvasSize = px(0, total)
		list.CanvasPosition = Vector2.zero
		panel.Size = px(572, y + height + 16)
		shield.Visible = #items > 0
	end
	return {
		show = show,
		visible = function()
			return shield.Visible
		end,
	}
end
