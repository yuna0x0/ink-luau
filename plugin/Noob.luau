--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Collection = game:GetService("CollectionService")
local Noob = {}

-- A movable block character. The pivot is at the torso, three studs above the feet.
function Noob.create(actionText: string?, objectText: string?): Model
	local model = Instance.new("Model")
	model.Name = "Noob"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local function part(name: string, size: Vector3, position: Vector3, color: Color3): Part
		local block = Instance.new("Part")
		block.Name = name
		block.Size = size
		block.Position = position
		block.Color = color
		block.Material = Enum.Material.SmoothPlastic
		block.Anchored = true
		block.TopSurface = Enum.SurfaceType.Smooth
		block.BottomSurface = Enum.SurfaceType.Smooth
		block.Parent = model
		return block
	end

	local yellow = Color3.fromRGB(245, 205, 48)
	local blue = Color3.fromRGB(13, 105, 172)
	local green = Color3.fromRGB(164, 189, 71)
	local limb = Vector3.new(1, 2, 1)
	local torso = part("Torso", Vector3.new(2, 2, 1), Vector3.zero, blue)
	model.PrimaryPart = torso
	part("Left Arm", limb, Vector3.new(-1.5, 0, 0), yellow)
	part("Right Arm", limb, Vector3.new(1.5, 0, 0), yellow)
	part("Left Leg", limb, Vector3.new(-0.5, -2, 0), green)
	part("Right Leg", limb, Vector3.new(0.5, -2, 0), green)

	local head = part("Head", Vector3.new(2, 1, 1), Vector3.new(0, 1.5, 0), yellow)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Head
	mesh.Scale = Vector3.one * 1.25
	mesh.Parent = head
	local face = Instance.new("Decal")
	face.Name = "face"
	face.Face = Enum.NormalId.Front
	face.ColorMapContent = Content.fromUri("rbxasset://textures/face.png")
	face.Parent = head

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Talk"
	prompt.ActionText = actionText or "Talk"
	prompt.ObjectText = objectText or model.Name
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt:AddTag("InkDialogueTalk")
	prompt.Parent = torso
	return model
end

-- A character left behind by Unlink still occupies its spot beside the first NPC.
function Noob.placeBeside(npc: Model, pivot: CFrame, name: string)
	local occupied: { [number]: boolean } = {}
	for _, item in Collection:GetTagged("InkDialogueTalk") do
		local part = item.Parent
		if part and part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			local offset = pivot:PointToObjectSpace(part.Position)
			if math.abs(offset.Z) < 2 and math.abs(offset.Y) < 6 then
				occupied[math.round(offset.X / 6)] = true
			end
		end
	end
	local slot = 1
	while occupied[slot] do
		slot = if slot > 0 then -slot else 1 - slot
	end
	local candidate = name
	local index = 1
	while workspace:FindFirstChild(candidate) do
		index += 1
		candidate = name .. " " .. index
	end
	npc.Name = candidate
	npc:PivotTo(pivot * CFrame.new(slot * 6, 0, 0))
end

return Noob
