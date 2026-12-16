--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local TextService = game:GetService("TextService")
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset
local gap = 7

-- A wrapped TextLabel reports the width of its longest line. Find the last
-- line separately so the first tag can use the space after its final word.
local function split(text: string, width: number, size: number): (string, string)
	local bounds = Vector2.new(width - gap, 1000000)
	local function height(value: string): number
		return TextService:GetTextSize(value, size, Enum.Font.BuilderSans, bounds).Y
	end
	if width <= gap then
		return "", text
	end
	local total = height(text)
	if total <= size then
		return "", text
	end
	local function lastBreak(stops: { number }): number
		local lo, hi = 0, #stops
		while lo < hi do
			local mid = math.ceil((lo + hi) / 2)
			if height(string.sub(text, 1, stops[mid])) < total then
				lo = mid
			else
				hi = mid - 1
			end
		end
		return stops[lo] or 0
	end
	local stops: { number } = {}
	for at in string.gmatch(text, "() +") do
		table.insert(stops, at - 1)
	end
	local last = lastBreak(stops)
	local tail = string.gsub(string.sub(text, last + 1), "^ +", "")
	-- The final run may wrap without a space, even after a speaker name.
	if last == 0 or height(tail) > size then
		table.clear(stops)
		for _, finish in utf8.graphemes(text) do
			table.insert(stops, finish)
		end
		last = lastBreak(stops)
		tail = string.sub(text, last + 1)
	end
	return string.sub(text, 1, last), tail
end

-- Keep a line and its tags in one transcript row. The badges wrap as units
-- until a single tag is wider than the panel, then its own text wraps.
return function(
	parent: GuiObject,
	text: string,
	tags: { string },
	color: string,
	size: number
): Frame
	local row = UI.row(parent, "Line", px(0, 0), UDim2.fromScale(1, 0), gap)
	row.AutomaticSize = Enum.AutomaticSize.Y
	local layout = row:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	layout.Wraps = true
	layout.ItemLineAlignment = Enum.ItemLineAlignment.Center
	local function inline(label: TextLabel, order: number)
		label.LayoutOrder = order
		label.TextTruncate = Enum.TextTruncate.None
		label.TextWrapped = true
		label.AutomaticSize = Enum.AutomaticSize.XY
	end
	if text ~= "" then
		local body = UI.text(row, "Text", text, px(0, 0), px(0, 0), color, nil, size)
		inline(body, 0)
		local prefix = UI.text(row, "Prefix", "", px(0, 0), px(0, 0), color, nil, size)
		prefix.LineHeight = 1.15
		inline(prefix, -1)
		local width, fontSize = 0, 0
		local function wrap()
			local available = row.AbsoluteSize.X
			if available < 1 or (available == width and body.TextSize == fontSize) then
				return
			end
			width, fontSize = available, body.TextSize
			prefix.Text, body.Text = split(text, width, fontSize)
			prefix.Visible = prefix.Text ~= ""
		end
		row:GetPropertyChangedSignal("AbsoluteSize"):Connect(wrap)
		body:GetPropertyChangedSignal("TextSize"):Connect(wrap)
		wrap()
	end
	for i, tag in tags do
		local badge =
			UI.text(row, "Tag", "# " .. tag, px(0, 0), px(0, 0), "muted", Enum.Font.Code, 15)
		inline(badge, i)
		UI.make("UIPadding", badge, {
			PaddingLeft = UDim.new(0, 7),
			PaddingRight = UDim.new(0, 7),
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
		})
		UI.make("UICorner", badge, { CornerRadius = UDim.new(0, 11) })
		UI.make("UIStroke", badge, {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = "dim",
			Transparency = 0.5,
		})
	end
	return row
end
