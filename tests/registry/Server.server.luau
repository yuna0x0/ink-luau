--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Run this place in Studio Play to exercise package imports and the debugger.
local shared = game:GetService("ReplicatedStorage")
local scripts = game:GetService("ServerScriptService")
for _, name in { "Pesde", "Wally" } do
	local api = require(shared[name].InkRoblox)
	local debugger = require(scripts[name].InkDebugger)
	local story = assert(api.ink.Compiler.new('VAR reply = "Hello!"\n{reply}\n-> END'):Compile())
	local options = { story = story:ToJson() }
	if name == "Wally" then
		local group = api.Server.group({ stories = { Quest = options, Shop = options } })
		assert(group.Quest ~= group.Shop and debugger.attachGroup(group, "Off"))
	else
		local server = api.Server.new(options)
		assert(not server:UsesStore() and debugger.attach(server, "Off"))
	end
	debugger.detach()
	assert(#api.Stories.list() == 0)
	script:SetAttribute(name, true)
end
