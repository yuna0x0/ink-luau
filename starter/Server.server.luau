--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

if
	not game:GetService("RunService"):IsRunning()
	or not script:IsDescendantOf(game:GetService("ServerScriptService"))
then
	return
end

local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Interaction = require(InkRoblox.Interaction)
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

-- The links follow the project and speaker when you rename or move them.
local function target(name: string): Instance
	local link = script:FindFirstChild(name)
	local value = if link and link:IsA("ObjectValue") then link.Value else nil
	return assert(value, `InkDialogue needs a {name} reference`)
end

local function replay(get: () -> Server.Server)
	return function(player: Player)
		-- Only the finished story restarts. Walking away preserves the pending choice.
		local story = get():GetStory(player)
		if story and not story.canContinue and #story.currentChoices == 0 then
			story:ResetState()
		end
	end
end

local single: Server.Server
local group: Server.Group? = nil
local stories: { [string]: Server.GroupStory } = {}
local prompts: { [string]: ProximityPrompt } = {}
local bound: { [ProximityPrompt]: boolean } = {}
if script:GetAttribute("InkMainDetached") ~= true then
	local prompt = target("NPC"):FindFirstChildWhichIsA("ProximityPrompt", true)
	assert(prompt, "InkDialogue needs a ProximityPrompt on the NPC")
	prompts.Main, bound[prompt] = prompt, true
	stories.Main = {
		story = Stories.read(target("Project")),
		onEnd = replay(function()
			return if group then group.Main else single
		end),
	}
end

local linked = false
local links = script:FindFirstChild("StoryLinks")
local children = if links and links:IsA("Folder") then links:GetChildren() else {}
for _, link in children do
	local id = link:GetAttribute("InkStoryId")
	if not link:IsA("ObjectValue") or type(id) ~= "string" then
		continue
	end
	local ref = link:FindFirstChild("Prompt")
	local talk = if ref and ref:IsA("ObjectValue") then ref.Value else nil
	local project = link.Value
	local json = project and Stories.locate(project) == project and Stories.tryRead(project)
	if
		not json
		or not talk
		or not talk:IsA("ProximityPrompt")
		or not talk:IsDescendantOf(workspace)
		or id == "Main"
		or stories[id]
		or bound[talk]
		or not Server.group
		or not Server.validId
		or not Server.validId(id)
	then
		warn("InkDialogue: check the project and prompt for " .. id)
		continue
	end
	linked = true
	prompts[id], bound[talk] = talk, true
	stories[id] = {
		story = json,
		onEnd = replay(function()
			return (group :: Server.Group)[id]
		end),
	}
end
if linked then
	-- Keep the remaining IDs even when only one grouped story is left.
	group = Server.group({ stories = stories })
else
	assert(stories.Main, "InkDialogue needs at least one linked story")
	single = Server.new(stories.Main)
end
local canDebug = game:GetService("RunService"):IsStudio()
for id, talk in prompts do
	local member = if group then group[id] else single
	canDebug = canDebug and not member:UsesStore()
	Interaction.bind(member, talk, nil, talk.MaxActivationDistance + 2)
end

-- Optional. Dialogue also runs without InkDebugger.
if canDebug then
	local link = script:FindFirstChild("Debugger")
	local debugger = if link and link:IsA("ObjectValue") then link.Value else nil
	if
		debugger
		and debugger:IsA("ModuleScript")
		and debugger:IsDescendantOf(game:GetService("ServerScriptService"))
		and debugger:GetAttribute("InkLibrary") == "InkDebugger"
	then
		local ok, module = pcall(require, debugger)
		if ok then
			local attached, err = pcall(function()
				if group then
					return module.attachGroup(group)
				end
				return module.attach(single)
			end)
			if not attached then
				warn("InkDebugger", err)
			end
		else
			warn("InkDebugger", module)
		end
	end
end
