--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The items that the story can give and take. A story can only name an item of
-- this list.

local ServerStorage = game:GetService("ServerStorage")

local PAPER = Color3.fromRGB(240, 226, 190)
local PRINT = Color3.fromRGB(58, 44, 36)
local STRIPE = Color3.fromRGB(150, 52, 44)

local function addText(parent: Instance, text: string, size: number, y: number)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.FontFace = Font.fromEnum(Enum.Font.BuilderSansBold)
	label.Position = UDim2.fromOffset(0, y)
	label.Size = UDim2.new(1, 0, 0, size)
	label.Text = text
	label.TextColor3 = PRINT
	label.TextSize = size
	label.Parent = parent
end

-- An upright card. The hand holds its lower edge, so that part has no text.
local function createTicket(): Tool
	local tool = Instance.new("Tool")
	tool.CanBeDropped = false
	tool.Name = "Ticket"
	tool.ToolTip = "One trip on the ferry"
	tool.Grip = CFrame.new(0, -0.8, 0)
	local handle = Instance.new("Part")
	handle.CanCollide = false
	handle.Color = PAPER
	handle.Massless = true
	handle.Material = Enum.Material.SmoothPlastic
	handle.Name = "Handle"
	handle.Size = Vector3.new(1.5, 1.2, 0.05)
	handle.Parent = tool
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.PixelsPerStud = 200
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.Parent = handle
		local stripe = Instance.new("Frame")
		stripe.BackgroundColor3 = STRIPE
		stripe.BorderSizePixel = 0
		stripe.Size = UDim2.new(1, 0, 0, 22)
		stripe.Parent = gui
		addText(gui, "FERRY", 84, 32)
		addText(gui, "ONE TRIP", 36, 112)
	end
	return tool
end

local templates: { [string]: Tool } = {}
for _, tool in { createTicket() } do
	templates[tool.Name] = tool
	tool.Parent = ServerStorage
end

local Items = {}

-- A tool that is held is in the character. Roblox copies the tools in
-- StarterGear to the backpack when the player spawns again.
local function places(player: Player): { Instance }
	local list: { Instance? } = {
		player.Character,
		player:FindFirstChildOfClass("Backpack"),
		player:FindFirstChild("StarterGear"),
	}
	local found = {}
	for index = 1, 3 do
		local place = list[index]
		if place then
			table.insert(found, place)
		end
	end
	return found
end

function Items.has(player: Player, name: any): boolean
	if not templates[name] then
		return false
	end
	for _, place in places(player) do
		local tool = place:FindFirstChild(name)
		if tool and tool:IsA("Tool") then
			return true
		end
	end
	return false
end

function Items.give(player: Player, name: any): boolean
	local template = templates[name]
	if not template or Items.has(player, name) then
		return false
	end
	for _, place in places(player) do
		if place ~= player.Character then
			template:Clone().Parent = place
		end
	end
	return true
end

function Items.take(player: Player, name: any): boolean
	if not Items.has(player, name) then
		return false
	end
	for _, place in places(player) do
		local tool = place:FindFirstChild(name)
		if tool and tool:IsA("Tool") then
			tool:Destroy()
		end
	end
	return true
end

return Items
