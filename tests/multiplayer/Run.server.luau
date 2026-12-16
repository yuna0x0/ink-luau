--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- A plugin that starts the multiplayer test when the test place opens in
-- Studio, and prints the result. See agent/decisions/0009-roblox-layer.md.

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StudioTestService = game:GetService("StudioTestService")

if RunService:IsEdit() and ServerStorage:WaitForChild("InkMultiplayerTest", 10) then
	task.wait(2)
	local ok, result = pcall(function()
		return StudioTestService:ExecuteMultiplayerTestAsync(2, "ink")
	end)
	print(`ink multiplayer: {if ok then result else `could not run: {result}`}`)
end
