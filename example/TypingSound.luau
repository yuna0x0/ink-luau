--!strict

-- A short sound while a line is typed, with a pitch for each speaker.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local InkRoblox = ReplicatedStorage:WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local Tags = require(InkRoblox.core.Tags)

-- The volume control of Roblox uses this file, so every player has it.
local SOUND = "rbxasset://sounds/volume_slider.ogg"
local PITCH: { [string]: number } = { Captain = 1.25, Clerk = 1.8 }
local OTHER_PITCH = 1.5
-- How much the pitch changes from sound to sound
local VARIATION = 0.05
-- A sound for each character would be a buzz.
local EVERY = 3

-- The volume of all typing sounds
local group = Instance.new("SoundGroup")
group.Name = "Typing"
group.Volume = 0.3
group.Parent = SoundService

-- Several, so that a sound can end while the next one starts
local sounds: { Sound } = {}
for _ = 1, 3 do
	local sound = Instance.new("Sound")
	sound.SoundGroup = group
	sound.SoundId = SOUND
	sound.Parent = group
	table.insert(sounds, sound)
end

local TypingSound = {}

local current: Client.Line? = nil
local characters = 0
local played = 0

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
	played += 1
	local sound = sounds[played % #sounds + 1]
	local pitch = PITCH[Tags.find(line.tags, "speaker") or ""] or OTHER_PITCH
	sound.PlaybackSpeed = pitch * (1 + (math.random() * 2 - 1) * VARIATION)
	sound:Play()
end

return TypingSound
