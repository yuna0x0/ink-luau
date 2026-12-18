--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local RunService = game:GetService("RunService")
if not RunService:IsRunning() or not RunService:IsClient() then
	return
end

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)
local Localisation = require(InkRoblox.Localisation)

-- Hide only the starter prompt while reading, including when the NPC streams in.
local reading = false
local hidden: { [ProximityPrompt]: boolean } = {}
local function hidePrompt(item: Instance)
	if reading and item:IsA("ProximityPrompt") and item.Enabled then
		hidden[item] = true
		item.Enabled = false
	end
end
CollectionService:GetInstanceAddedSignal("InkDialogueTalk"):Connect(hidePrompt)

-- Opt in only when the game uses the standard Roblox reset button.
local locked = false
local function resetButton(disable: boolean)
	if locked == disable or (disable and not script:GetAttribute("DisableResetDuringDialogue")) then
		return
	end
	local ok, current = pcall(StarterGui.GetCore, StarterGui, "ResetButtonCallback")
	if ok and current == disable then
		local changed = pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", not disable)
		if changed then
			locked = disable
		end
	elseif ok and not disable then
		locked = false
	end
end

local function finish()
	resetButton(false)
	reading = false
	for prompt in hidden do
		if prompt.Parent then
			prompt.Enabled = true
		end
	end
	table.clear(hidden)
end

script.Destroying:Connect(finish)

local translator = Localisation.getTranslator()
local client: Client.Client
local view = DialogueView.new({
	parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	onChoose = function(index)
		client:Choose(index)
	end,
	onClose = finish,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})

client = Client.new({
	onTurn = function(turn)
		reading = true
		for _, prompt in CollectionService:GetTagged("InkDialogueTalk") do
			hidePrompt(prompt)
		end
		view:Show(turn)
		if reading then
			resetButton(true)
		end
	end,
	onStop = function()
		view:Hide()
		finish()
	end,
})
