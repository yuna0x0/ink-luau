--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Server = require(script.Parent.Server)

local Interaction = {}
local lastStart: { [Player]: number } = setmetatable({}, { __mode = "k" })

local function inRange(character: Model, prompt: ProximityPrompt, distance: number): boolean
	if not prompt.Enabled or not prompt:IsDescendantOf(workspace) then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsDescendantOf(workspace) then
		return false
	end

	local parent = prompt.Parent
	local position: Vector3
	if parent and parent:IsA("BasePart") then
		position = parent.Position
	elseif parent and parent:IsA("Attachment") then
		position = parent.WorldPosition
	elseif parent and parent:IsA("Model") and parent.PrimaryPart then
		position = parent.PrimaryPart.Position
	else
		return false
	end
	return (root.Position - position).Magnitude <= distance
end

-- Start at a knot, or resume with nil. Walking beyond distance ends the
-- conversation. Use an anchored or server-owned NPC. Call the result to unbind.
function Interaction.bind(
	server: Server.Server,
	prompt: ProximityPrompt,
	knot: string?,
	distance: number
): () -> ()
	local bound = true
	local triggered = prompt.Triggered:Connect(function(player)
		local character = player.Character
		local now = os.clock()
		if
			not character
			or server:IsTalking(player)
			or now - (lastStart[player] or -math.huge) < 0.25
			or not inRange(character, prompt, math.min(prompt.MaxActivationDistance, distance))
		then
			return
		end
		lastStart[player] = now
		server:StartInteraction(player, function()
			return bound and player.Character == character and inRange(character, prompt, distance)
		end, knot)
	end)

	local destroying: RBXScriptConnection
	local function unbind()
		bound = false
		triggered:Disconnect()
		destroying:Disconnect()
	end
	destroying = prompt.Destroying:Connect(unbind)
	return unbind
end

return Interaction
