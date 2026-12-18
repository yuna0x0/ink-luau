--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local TextService = game:GetService("TextService")
local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local Logo = require(script.Parent.Logo)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset

local icons: { [string]: string } = { example = "book", add = "newFile" }

return function(
	parent: Frame,
	projects: { Controls.Item },
	files: { Controls.Item },
	showSetup: () -> ()
)
	local empty = UI.frame(parent, "Empty", px(0, 0), UDim2.fromScale(1, 1), "canvas")
	local cat = UI.make("ImageLabel", empty, {
		Name = "BlobCat",
		AnchorPoint = Vector2.new(0.5, 0),
		ScaleType = Enum.ScaleType.Fit,
		ImageColor3 = "text",
		ImageTransparency = 0.8,
	})
	local mask = Logo.cat()
	if mask then
		cat.ImageContent = mask
	else
		local face = UI.text(
			cat,
			"Cat",
			"=^..^=",
			UDim2.fromScale(0.5, 0),
			UDim2.new(0, 180, 1, 0),
			"dim",
			Enum.Font.Code,
			34
		)
		face.AnchorPoint = Vector2.new(0.5, 0)
		face.TextXAlignment = Enum.TextXAlignment.Center
	end

	local function actions(items: { Controls.Item }): { TextButton }
		local group = {}
		for _, item in items do
			local button =
				UI.button(empty, item.key, Language.text(item.key), px(0, 0), px(0, 0), "flat")
			button.TextXAlignment = Enum.TextXAlignment.Left
			UI.make(
				"UIPadding",
				button,
				{ PaddingLeft = UDim.new(0, 50), PaddingRight = UDim.new(0, 16) }
			)
			local outline = UI.make(
				"UIStroke",
				button,
				{ ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = "line" }
			)
			local slot = UI.make(
				"Frame",
				button,
				{ Name = "Symbol", Position = px(-34, 0), Size = UDim2.new(0, 22, 1, 0) }
			)
			Controls.icon(slot, icons[item.key] or item.key, "accent")
			UI.hover(button, function(over)
				UI.paint(outline, "Color", if over then "accent" else "line")
			end)
			button.Activated:Connect(function()
				if empty.Visible and button.Visible then
					item.action()
				end
			end)
			table.insert(group, button)
		end
		return group
	end

	local start = actions(projects)
	local project = actions(files)
	local setup =
		UI.button(empty, "setupNPC", Language.text("setupNPC") .. "…", px(0, 0), px(0, 0), "flat")
	UI.paint(setup, "TextColor3", "accent")
	setup.AnchorPoint = Vector2.new(0.5, 0)
	setup.Visible = false
	setup.Activated:Connect(function()
		if empty.Visible and setup.Visible then
			showSetup()
		end
	end)
	local current = start
	local function layout()
		local size = empty.AbsoluteSize
		if not empty.Visible or size.X < 1 or size.Y < 1 then
			return
		end
		-- Keep translated labels intact. Stack the actions in a narrow editor.
		local single = #current == 1
		local width = if single then 0 else 206
		for _, button in current do
			local bounds = TextService:GetTextSize(
				button.Text,
				button.TextSize,
				button.Font,
				Vector2.new(1024, 100)
			)
			width = math.max(width, math.ceil(bounds.X) + 70)
		end
		local gap = if size.Y < 340 then 8 else 12
		local columns = if not single and width * 2 + gap <= size.X - 48 then 2 else 1
		local rows = math.ceil(#current / columns)
		if columns == 1 and not single then
			width = math.max(width, 224)
		end
		width = math.min(width, size.X - 32)
		local height = if single or size.Y < 340 then 44 else 52
		local gridHeight = rows * (height + gap) - gap
		local linkHeight = if setup.Visible then 34 + gap else 0
		local linkWidth = math.min(size.X - 32, math.max(380, width))
		local space = if size.Y < 340 then 16 else 28
		local catHeight = math.clamp(
			size.Y - gridHeight - linkHeight - space - 40,
			0,
			if current == start then 144 else 126
		)
		local top = math.floor((size.Y - gridHeight - linkHeight - space - catHeight) / 2)
		setup.Size = px(linkWidth, 34)
		setup.Position = UDim2.new(0.5, 0, 0, top + catHeight + space + gridHeight + gap)
		cat.Position = UDim2.new(0.5, 0, 0, top)
		cat.Size = px(math.round(catHeight * 10 / 9), catHeight)
		local x = math.floor((size.X - columns * (width + gap) + gap) / 2)
		for index, button in current do
			local col = (index - 1) % columns
			local row = math.floor((index - 1) / columns)
			button.Position =
				px(x + col * (width + gap), top + catHeight + space + row * (height + gap))
			button.Size = px(width, height)
		end
	end
	empty:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	return function(visible: boolean, hasProject: boolean, offerSetup: boolean)
		empty.Visible = visible
		current = if hasProject then project else start
		setup.Visible = offerSetup
		for _, group in { start, project } do
			for _, button in group do
				button.Visible = group == current
			end
		end
		layout()
	end
end
