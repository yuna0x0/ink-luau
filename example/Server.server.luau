--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Two characters on a pier who share one story. Coins and items belong to the
-- game, and the story reaches them only through the functions bound below.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local InkRoblox = ReplicatedStorage:WaitForChild("InkRoblox")
local Server = require(InkRoblox.Server)
local Items = require(script.Parent.Items)
local Pier = require(script.Parent.Pier)
local ink = require(InkRoblox.ink) :: any

local TALK_DISTANCE = 12

-- A story saved by the Studio plugin is compiled already. For that, use
-- `require(InkRoblox.Stories).read(ServerStorage.InkStories.ferry)`.
local source = (ServerStorage:WaitForChild("ferry") :: StringValue).Value
local story = ink.Compiler.new(source, { sourceFilename = "ferry.ink" }):Compile():ToJson()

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

local function coinsOf(player: Player): IntValue
	return (player :: any).leaderstats.Coins
end

local function addCoins(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = 5
	coins.Parent = stats
	stats.Parent = player
end
Players.PlayerAdded:Connect(addCoins)
for _, player in Players:GetPlayers() do
	addCoins(player)
end

Pier.build()

local server = Server.new({
	story = story,
	store = getStore(),
	setup = function(player, playerStory)
		-- `true`: has no effect on the game, so ink may call it early.
		playerStory:BindExternalFunction("coins", function()
			return coinsOf(player).Value
		end, true)
		playerStory:BindExternalFunction("pay", function(amount)
			local coins = coinsOf(player)
			if type(amount) ~= "number" or amount < 0 or coins.Value < amount then
				return false
			end
			coins.Value -= amount
			return true
		end)
		playerStory:BindExternalFunction("has", function(item)
			return Items.has(player, item)
		end, true)
		playerStory:BindExternalFunction("give", function(item)
			return Items.give(player, item)
		end)
		playerStory:BindExternalFunction("take", function(item)
			return Items.take(player, item)
		end)
	end,
})

local talkingTo: { [Player]: BasePart } = {}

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
	prompt.Triggered:Connect(function(player)
		if not server:IsTalking(player) and server:Start(player, knot) then
			talkingTo[player] = root
		end
	end)
end

addCharacter("Captain", "captain", Vector3.new(-6, 3, 0), Color3.fromRGB(88, 124, 190))
addCharacter("Clerk", "clerk", Vector3.new(6, 3, 0), Color3.fromRGB(198, 120, 92))

-- Walking away ends the conversation.
while true do
	task.wait(0.5)
	for player, root in talkingTo do
		local character = player.Character
		if not server:IsTalking(player) then
			talkingTo[player] = nil
		elseif
			not character
			or (character:GetPivot().Position - root.Position).Magnitude > TALK_DISTANCE
		then
			talkingTo[player] = nil
			server:Stop(player)
		end
	end
end
