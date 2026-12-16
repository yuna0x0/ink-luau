--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The scenery of the example: a pier in the evening.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local WOOD = Color3.fromRGB(133, 97, 66)
local DARK_WOOD = Color3.fromRGB(88, 64, 46)

local Pier = {}

local function part(name: string, size: Vector3, position: Vector3, color: Color3): Part
	local block = Instance.new("Part")
	block.Anchored = true
	block.Color = color
	block.Material = Enum.Material.WoodPlanks
	block.Name = name
	block.Position = position
	block.Size = size
	block.Parent = Workspace
	return block
end

local function lantern(position: Vector3)
	part("Post", Vector3.new(0.6, 8, 0.6), position + Vector3.yAxis * 4, DARK_WOOD)
	local glass = part(
		"Lantern",
		Vector3.new(1, 1.2, 1),
		position + Vector3.yAxis * 8,
		Color3.fromRGB(214, 150, 84)
	)
	glass.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Brightness = 1
	light.Color = glass.Color
	light.Range = 22
	light.Parent = glass
end

function Pier.build()
	Lighting.Brightness = 1.4
	Lighting.ClockTime = 17.7
	Lighting.ExposureCompensation = -0.35
	Lighting.GeographicLatitude = 20
	Lighting.OutdoorAmbient = Color3.fromRGB(120, 105, 125)
	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Color = Color3.fromRGB(255, 190, 150)
	atmosphere.Decay = Color3.fromRGB(120, 90, 120)
	atmosphere.Density = 0.32
	atmosphere.Glare = 0.4
	atmosphere.Haze = 1.6
	atmosphere.Parent = Lighting

	Workspace.Terrain:FillBlock(
		CFrame.new(0, -9, 0),
		Vector3.new(1000, 12, 1000),
		Enum.Material.Water
	)
	part("Pier", Vector3.new(36, 1, 44), Vector3.new(0, -0.5, 6), WOOD)
	for _, x in { -17, 17 } do
		for _, z in { -14, 6, 26 } do
			part("Pile", Vector3.new(1.4, 12, 1.4), Vector3.new(x, -5.4, z), DARK_WOOD)
		end
		lantern(Vector3.new(x, 0, -14))
		lantern(Vector3.new(x, 0, 6))
	end

	-- The ferry
	local white, red = Color3.fromRGB(176, 170, 160), Color3.fromRGB(120, 50, 46)
	for _, piece in
		{
			part("Hull", Vector3.new(44, 7, 14), Vector3.new(0, -2, -26), red),
			part("Deck", Vector3.new(42, 1, 13), Vector3.new(0, 2, -26), white),
			part("Cabin", Vector3.new(20, 6, 9), Vector3.new(4, 5.5, -27), white),
			part("Funnel", Vector3.new(3, 6, 3), Vector3.new(8, 11.5, -27), red),
		}
	do
		piece.Material = Enum.Material.SmoothPlastic
	end
	for x = -4, 12, 4 do
		local window = part(
			"Window",
			Vector3.new(2, 2, 0.2),
			Vector3.new(x, 6, -22.4),
			Color3.fromRGB(206, 160, 96)
		)
		window.Material = Enum.Material.Neon
	end

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.CFrame = CFrame.new(0, 0.1, 12)
	spawnLocation.Size = Vector3.new(8, 0.2, 8)
	spawnLocation.Transparency = 1
	spawnLocation.Parent = Workspace
end

-- A character from Roblox, or a block if that cannot be loaded.
function Pier.addFigure(name: string, position: Vector3, coat: Color3): Model
	local description = Instance.new("HumanoidDescription")
	description.HeadColor = Color3.fromRGB(196, 146, 112)
	description.TorsoColor = coat
	description.LeftArmColor = coat
	description.RightArmColor = coat
	description.LeftLegColor = Color3.fromRGB(52, 54, 68)
	description.RightLegColor = Color3.fromRGB(52, 54, 68)
	local ok, figure = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(
			description,
			Enum.HumanoidRigType.R15
		)
	end)
	if not ok then
		figure = Instance.new("Model")
		local block = part("HumanoidRootPart", Vector3.new(2, 5, 1), Vector3.zero, coat)
		block.Parent = figure
		figure.PrimaryPart = block
	end
	local humanoid = figure:FindFirstChildOfClass("Humanoid")
	if humanoid then
		-- The prompt and the dialogue show the name.
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	figure.Name = name
	figure:PivotTo(CFrame.lookAlong(position, Vector3.zAxis))
	local root = figure.PrimaryPart :: BasePart
	root.Anchored = true
	figure.Parent = Workspace
	return figure
end

return Pier
