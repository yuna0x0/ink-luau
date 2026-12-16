--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- A short sound while a line is typed, with a pitch for each speaker.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local InkRoblox = ReplicatedStorage:WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local Tags = require(InkRoblox.core.Tags)

-- The volume control of Roblox uses this file, so every player has it.
local SOUND = "rbxasset://sounds/volume_slider.ogg"
local VOLUME = 1
local PITCH: { [string]: number } = { Captain = 1.25, Clerk = 1.8 }
local OTHER_PITCH = 1.5
-- How much the pitch changes from sound to sound
local VARIATION = 0.05
-- A sound for each character would be a buzz.
local EVERY = 3
-- A slow frame can reveal several letters at once.
local MIN_INTERVAL = 0.05

-- Dialogue is local to the player and stays at the same level as the camera moves.
local output = Instance.new("AudioDeviceOutput")
output.Name = "Typing"
output.Parent = SoundService

-- Let each tick decay while the next one starts.
local sounds: { AudioPlayer } = {}
for _ = 1, 3 do
	local sound = Instance.new("AudioPlayer")
	sound.Asset = SOUND
	sound.Volume = VOLUME
	sound.Parent = output
	local wire = Instance.new("Wire")
	wire.SourceInstance = sound
	wire.TargetInstance = output
	wire.Parent = sound
	table.insert(sounds, sound)
end

local TypingSound = {}

local current: Client.Line? = nil
local characters = 0
local played = 0
local nextTick = 0

-- Called for each character revealed by DialogueView.
function TypingSound.play(line: Client.Line, character: string)
	if line ~= current then
		current = line
		characters = 0
	end
	if string.find(character, "^[%s%p]") then
		return
	end
	characters += 1
	if characters % EVERY ~= 1 then
		return
	end
	local now = os.clock()
	if now < nextTick then
		return
	end
	nextTick = now + MIN_INTERVAL
	played += 1
	local sound = sounds[played % #sounds + 1]
	local pitch = PITCH[Tags.find(line.tags, "speaker") or ""] or OTHER_PITCH
	sound.PlaybackSpeed = pitch * (1 + (math.random() * 2 - 1) * VARIATION)
	sound.TimePosition = 0
	sound:Play()
end

return TypingSound
