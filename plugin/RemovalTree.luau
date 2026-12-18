--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Studio = game:GetService("StudioService")
local UI = require(script.Parent.UI)
local Controls = require(script.Parent.Controls)
local px = UDim2.fromOffset

-- Use the same class artwork as Explorer, including each theme's script icons.
local function icon(parent: Instance, object: Instance, x: number, y: number)
	local ok, data = pcall(Studio.GetClassIcon, Studio, object.ClassName)
	if ok and data and data.Image then
		UI.make("ImageLabel", parent, {
			Name = "ClassIcon",
			Image = data.Image,
			ImageRectOffset = data.ImageRectOffset,
			ImageRectSize = data.ImageRectSize,
			Size = px(16, 16),
			Position = px(x, y),
		})
	else
		Controls.icon(
			UI.make("Frame", parent, { Position = px(x, y), Size = px(16, 16) }),
			"openProject",
			"muted"
		)
	end
end

-- A single expanded level shows the exact removal roots. Descendants are read-only.
return function(
	parent: ScrollingFrame,
	width: number,
	top: number,
	roots: { Instance },
	resize: (number) -> ()
)
	local tree =
		UI.make("Frame", parent, { Name = "Items", Position = px(0, top), Size = px(width, 0) })
	local open: { [Instance]: boolean } = {}
	local names: { [Instance]: string } = {}
	local paths: { [Instance]: string } = {}
	local containers: { [Instance]: Instance } = {}
	local treeItems: { [Instance]: { Instance } } = {}
	local function snapshot(object: Instance)
		names[object] = object.Name
		local children = object:GetChildren()
		table.sort(children, function(a: Instance, b: Instance)
			return a.Name < b.Name
		end)
		treeItems[object] = children
		for _, child in children do
			snapshot(child)
		end
	end
	for _, item in roots do
		local container = item.Parent
		if container then
			containers[item] = container
			paths[item] = Controls.location(container)
			snapshot(item)
		end
	end
	local y = 0
	local draw: () -> ()
	local function branch(object: Instance, depth: number)
		local children = treeItems[object]
		local row = if #children > 0
			then UI.button(tree, "Branch", "", px(0, y), px(width, 32), "flat")
			else UI.make(
				"Frame",
				tree,
				{ Name = "Leaf", Position = px(0, y), Size = px(width, 32) }
			)
		local x = depth * 22
		if #children > 0 then
			local arrow = UI.make(
				"Frame",
				row,
				{ Name = "Disclosure", Position = px(x, 5), Size = px(22, 22) }
			)
			Controls.icon(arrow, "expand", "muted")
			arrow.Icon.Rotation = if open[object] then 90 else 0
			row.Activated:Connect(function()
				open[object] = not open[object]
				draw()
			end)
		end
		icon(row, object, x + 26, 8)
		local name = UI.text(
			row,
			"Item",
			names[object],
			px(0, 0),
			px(0, 0),
			"text",
			Enum.Font.RobotoMono,
			16
		)
		name.TextTruncate = Enum.TextTruncate.None
		local bottom = Controls.wrap(name, x + 50, 2, width - x - 56)
		local h = math.max(32, bottom + 3)
		row.Size = px(width, h)
		y += h
		if open[object] then
			for _, child in children do
				branch(child, depth + 1)
			end
		end
	end
	function draw()
		UI.clear(tree)
		y = 0
		for _, item in roots do
			local container = containers[item]
			if container then
				local path = UI.text(
					tree,
					"Location",
					paths[item],
					px(0, 0),
					px(0, 0),
					"muted",
					Enum.Font.RobotoMono,
					15
				)
				path.TextTruncate = Enum.TextTruncate.None
				icon(tree, container, 3, y + 9)
				y = Controls.wrap(path, 27, y + 5, width - 32) + 2
				branch(item, 1)
				y += 5
			end
		end
		tree.Size = px(width, y)
		resize(top + y)
	end
	draw()
end
