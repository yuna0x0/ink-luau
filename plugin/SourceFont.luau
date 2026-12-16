--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local AssetService = game:GetService("AssetService")
local Data = require(script.Parent.core.FontData)
local Editor = require(script.Parent.core.Editor)
local Theme = require(script.Parent.Theme)

-- Studio exposes its QFont to the desktop editor only. Use the bundled glyphs
-- on simple lines and keep native text shaping for Unicode, tabs and long lines.
local function atlas(): Content
	local size = Vector2.new(Data.width, Data.height)
	local pixels = buffer.create(Data.width * Data.height * 4)
	local offset = 0
	for count, alpha in string.gmatch(Data.runs, "(%x%x)(%x%x)") do
		local rgba = 0xFFFFFF + (tonumber(alpha, 16) :: number) * 0x1000000
		for _ = 1, tonumber(count, 16) :: number do
			buffer.writeu32(pixels, offset, rgba)
			offset += 4
		end
	end
	assert(offset == buffer.len(pixels), "Incomplete glyph atlas")
	local image = AssetService:CreateEditableImage({ Size = size })
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return Content.fromObject(image)
end
local ok, content = pcall(atlas)
local rect = Vector2.new(18, 34)

-- Reuse glyphs by visible row. The native box still handles selection and
-- input. Place every glyph on that box's measured character grid.
return function(label: TextLabel, advance: number, height: number)
	local glyphs: { ImageLabel } = {}
	local previous: Editor.Row? = nil
	local dark: boolean? = nil
	local used = 0
	return function(row: Editor.Row)
		if row == previous and dark == Theme.dark then
			return
		end
		previous, dark = row, Theme.dark
		local before = used
		used = 0
		if not ok or #row.text > 150 or string.find(row.text, "[^ -~]") then
			label.Text = Editor.color(row.rich, Theme.syntax)
		else
			label.Text = ""
			local base = Theme.color("text")
			local ranges = row.ranges
			local rangeIndex = 1
			local segment = ranges[rangeIndex]
			local tint = base
			for i = 1, #row.text do
				if segment and i > segment.last then
					rangeIndex += 1
					segment = ranges[rangeIndex]
					tint = base
				end
				if segment and i == segment.first then
					tint = Color3.fromHex(Theme.syntax[segment.role])
				end
				local glyph = string.byte(row.text, i) - 32
				if glyph == 0 then
					continue
				end
				used += 1
				local image = glyphs[used]
				if not image then
					image = Instance.new("ImageLabel")
					image.Name = "Glyph"
					image.BackgroundTransparency = 1
					image.Size = UDim2.fromOffset(math.round(9 * height / 17), height)
					image.ImageContent = content
					image.ImageRectSize = rect
					image.Parent = label
					glyphs[used] = image
				end
				image.ImageRectOffset =
					Vector2.new((glyph % 16) * 20 + 1, math.floor(glyph / 16) * 40 + 1)
				image.Position = UDim2.fromOffset(math.round((i - 1) * advance), 0)
				image.ImageColor3 = tint
				image.Visible = true
			end
		end
		for i = used + 1, before do
			glyphs[i].Visible = false
		end
	end
end
