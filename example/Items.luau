--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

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

local template = createTicket()
template.Parent = ServerStorage
local Items = {}

-- A ticket can be equipped or in the backpack. Never copy one to StarterGear.
function Items.showTicket(player: Player, owned: boolean)
	local backpack = player:FindFirstChildOfClass("Backpack")
	local found = false
	for _, place in { player.Character, backpack } do
		if place then
			for _, item in place:GetChildren() do
				if item:IsA("Tool") and item:GetAttribute("FerryTicket") then
					if owned and not found then
						found = true
					else
						item:Destroy()
					end
				end
			end
		end
	end
	if owned and not found and backpack then
		local ticket = template:Clone()
		ticket:SetAttribute("FerryTicket", true)
		ticket.Parent = backpack
	end
end

return Items
