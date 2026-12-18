--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Both packages must connect to the remote created by their server module.
local shared = game:GetService("ReplicatedStorage")
for _, name in { "Pesde", "Wally" } do
	local api = require(shared[name].InkRoblox)
	local client = api.Client.new({ onTurn = function() end, onStop = function() end })
	assert(not client:CanChoose(1))
	client:Disconnect()
	script:SetAttribute(name, true)
end
