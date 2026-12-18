--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local Workspace = game:GetService("Workspace")

local InkRoblox = ReplicatedStorage:WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)
local Localisation = require(InkRoblox.Localisation)
local Tags = require(InkRoblox.core.Tags)
-- Roblox copies the scripts of a player one by one.
local SpeakerCamera = require(script.Parent:WaitForChild("SpeakerCamera"))
local TypingSound = require(script.Parent:WaitForChild("TypingSound"))

-- The story names an animation, and the game decides what that is.
local ANIMATIONS = {
	cheer = "rbxassetid://507770677",
	point = "rbxassetid://507770453",
	wave = "rbxassetid://507770239",
}

local function perform(line: Client.Line)
	local character = Workspace:FindFirstChild(Tags.find(line.tags, "speaker") or "")
	if not character or not character:IsA("Model") then
		return
	end
	SpeakerCamera.focus(character)
	local id = ANIMATIONS[Tags.find(line.tags, "anim") or ""]
	local animator = character:FindFirstChildWhichIsA("Animator", true)
	if id and animator then
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		local track = animator:LoadAnimation(animation)
		track.Looped = false
		track:Play()
	end
end

-- The controls of Roblox to walk and jump, for keyboard, gamepad and touch
local movement = StarterPlayer:WaitForChild("PlayerModule")
	:WaitForChild("InputContexts")
	:WaitForChild("CharacterContext") :: InputContext

local function setTalking(talking: boolean)
	movement.Enabled = not talking
	ProximityPromptService.Enabled = not talking
	GuiService.TouchControlsEnabled = not talking
	-- The backpack of Roblox is where the dialogue box is.
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, not talking)
end

local function finish()
	setTalking(false)
	SpeakerCamera.release()
end

local translator = Localisation.getTranslator()
local embedded = LocalizationService:FindFirstChild("Story")
local original = if embedded and embedded:IsA("LocalizationTable")
	then embedded:GetTranslator("en-us")
	else nil

local function label(source: string): string
	return Localisation.translate(
		translator,
		{ text = source, tags = { "loc: ui." .. string.lower(source) } }
	)
end

local function translatePrompt(prompt: Instance)
	if prompt:IsA("ProximityPrompt") then
		prompt.ActionText = label("Talk")
		prompt.ObjectText = label(prompt.Name)
	end
end

local function translatePrompts()
	for _, prompt in CollectionService:GetTagged("FerryTalk") do
		translatePrompt(prompt)
	end
end

CollectionService:GetInstanceAddedSignal("FerryTalk"):Connect(translatePrompt)
translator:GetPropertyChangedSignal("LocaleId"):Connect(translatePrompts)
translatePrompts()

local client: Client.Client
local view = DialogueView.new({
	parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	onChoose = function(index)
		client:Choose(index)
	end,
	onClose = finish,
	onLine = perform,
	onType = TypingSound.play,
	translateSpeaker = label,
	translate = function(item)
		-- An edit can keep the original localization key. Show the new line until
		-- the translation table has been updated to match it.
		if Localisation.translate(original, item) ~= item.text then
			return item.text
		end
		return Localisation.translate(translator, item)
	end,
})
client = Client.new({
	onTurn = function(turn)
		setTalking(true)
		view:Show(turn)
	end,
	onStop = function()
		view:Hide()
		finish()
	end,
})
