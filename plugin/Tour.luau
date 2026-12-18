--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Controls = require(script.Parent.Controls)
local Language = require(script.Parent.core.Language)
local UI = require(script.Parent.UI)
local px = UDim2.fromOffset
local t = Language.text
local Tour = {}

local function preview(parent: Instance, name: string, y: number): boolean
	local images = script.Parent:FindFirstChild("TourImages")
	local source = images and images:FindFirstChild(name)
	if not source or not source:IsA("StringValue") then
		return false
	end
	-- Only decode the current screenshot. The text and controls also work without images.
	local size = Vector2.new(448, 448)
	local encoding = game:GetService("EncodingService")
	local base64 = string.gsub(source.Value, "%s", "")
	local data = encoding:Base64Decode(buffer.fromstring(base64))
	local compression = Enum.CompressionAlgorithm.Zstd
	if encoding:GetDecompressedBufferSize(data, compression) ~= size.X * size.Y * 4 then
		return false
	end
	local pixels = encoding:DecompressBuffer(data, compression)
	local image = game:GetService("AssetService"):CreateEditableImage({ Size = size })
	if not image then
		return false
	end
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	local picture = UI.make("ImageLabel", parent, {
		Name = "Screenshot",
		Position = px(0, y),
		Size = px(224, 224),
		ImageContent = Content.fromObject(image),
	})
	picture.Destroying:Once(function()
		image:Destroy()
	end)
	UI.make("UICorner", picture, { CornerRadius = UDim.new(0, 6) })
	return true
end

-- Each step stands on its own and can be revisited in any order.
function Tour.render(
	parent: Instance,
	width: number,
	index: number,
	npc: Model,
	story: Folder,
	go: (number) -> ()
): number
	local gap = 5
	local cell = (width - 2 * gap) / 3
	for i, key in { "tourNPC", "tourStory", "tourTest" } do
		local tab = UI.button(
			parent,
			"Step" .. i,
			tostring(i) .. "  " .. t(key),
			px((cell + gap) * (i - 1), 0),
			px(cell, 38),
			"flat"
		)
		tab.Selected = i == index
		if tab.Selected then
			UI.frame(tab, "Current", UDim2.new(0, 0, 1, -2), px(cell, 2), "accent")
		end
		tab.Activated:Connect(function()
			if not tab.Selected then
				go(i)
			end
		end)
	end
	local locale = Language.locale()
	local screenshot = if index == 1
		then "character"
		elseif index == 2 then locale .. "-story"
		else locale .. "-play"
	local ok, drawn = pcall(preview, parent, screenshot, 56)
	local x = if ok and drawn then 244 else 0
	local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
	local action = if prompt and prompt.ActionText ~= "" then prompt.ActionText else t("talk")
	local text = if index == 1
		then t("tourMove")
		elseif index == 2 then t("tourWrite", {
			file = Controls.code(tostring(story:GetAttribute("InkMain") or "main.ink")),
			save = "<b>" .. t("save") .. "</b>",
		})
		else t("tourPlay", { talk = "<b>" .. Controls.escape(action) .. "</b>" })
	local label = UI.text(parent, "Instruction", text, px(0, 0), px(0, 0))
	label.RichText = index ~= 1
	label.TextTruncate = Enum.TextTruncate.None
	local bottom = Controls.wrap(label, x, 56, width - x)
	if index ~= 3 then
		local path = Controls.location(if index == 1 then npc else story)
		local location =
			UI.text(parent, "Location", path, px(0, 0), px(0, 0), "muted", Enum.Font.RobotoMono, 15)
		location.TextTruncate = Enum.TextTruncate.None
		bottom = Controls.wrap(location, x, bottom + 14, width - x)
	end
	return math.max(bottom, if x > 0 then 280 else 0)
end

return Tour
