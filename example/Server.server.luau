--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The two speakers share one saved story per player.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local InkRoblox = ReplicatedStorage:WaitForChild("InkRoblox")
local Interaction = require(InkRoblox.Interaction)
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)
local Items = require(script.Parent.Items)
local Pier = require(script.Parent.Pier)

local TALK_DISTANCE = 12

-- The editor can rename the project without breaking either prompt.
local function ferryProject(): Folder
	local project: Folder? = nil
	local _, conflict = Stories.root()
	assert(not conflict, "Check the ink project folder in ServerStorage")
	for _, folder in Stories.list() do
		if folder:GetAttribute("InkFerry") == true then
			assert(not project, "More than one ink project has InkFerry enabled")
			project = folder
		end
	end
	return assert(project, "Set InkFerry on the Ferry project in ServerStorage")
end

-- Data stores work in a published place. In Studio, keep the saves in memory.
local function getStore(): any
	if not RunService:IsStudio() then
		return DataStoreService:GetDataStore("InkExample")
	end
	local values: { [string]: any } = {}
	return {
		UpdateAsync = function(_, key: string, change: (any) -> ...any)
			local value = change(values[key])
			if value ~= nil then
				values[key] = value
			end
		end,
	}
end

-- Coins and the tool mirror the same story snapshot. A respawn cannot grant
-- a second ticket or reset the price paid for the first one.
local server: Server.Server
local function display(player: Player, saveChange: boolean)
	local story = server:GetStory(player)
	if not story then
		return
	end
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Coins")
	if coins and coins:IsA("IntValue") then
		local balance = story.variablesState.balance or 0
		if saveChange and coins.Value ~= balance then
			server:Save(player)
		end
		coins.Value = balance
	end
	Items.showTicket(player, story.variablesState.ticket == true)
end

local function join(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = stats
	stats.Parent = player
	player.CharacterAdded:Connect(function()
		task.defer(display, player, false)
	end)
	player.ChildAdded:Connect(function(child)
		if child:IsA("Backpack") then
			task.defer(display, player, false)
		end
	end)
end
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	join(player)
end

Pier.build()

server = Server.new({
	story = Stories.read(ferryProject()),
	store = getStore(),
	onReady = function(player)
		task.defer(display, player, false)
	end,
	onTurn = function(player)
		display(player, true)
	end,
})

local function addCharacter(name: string, knot: string, position: Vector3, color: Color3)
	local root = Pier.addFigure(name, position, color).PrimaryPart :: BasePart
	local prompt = Instance.new("ProximityPrompt")
	-- Keep the speaker ID stable when the client changes the displayed name.
	prompt.Name = name
	prompt.AutoLocalize = false
	prompt.ActionText = "Talk"
	prompt.ObjectText = name
	prompt:AddTag("FerryTalk")
	prompt.MaxActivationDistance = TALK_DISTANCE - 2
	prompt.RequiresLineOfSight = false
	prompt.Parent = root
	Interaction.bind(server, prompt, knot, TALK_DISTANCE)
end

addCharacter("Captain", "captain", Vector3.new(-6, 3, 0), Color3.fromRGB(88, 124, 190))
addCharacter("Clerk", "clerk", Vector3.new(6, 3, 0), Color3.fromRGB(198, 120, 92))
