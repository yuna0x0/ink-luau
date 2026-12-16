--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Runs the tests inside Roblox. Returned as a function, so that the server
-- script of the test place and tools/studio.luau can both use it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local spec = require("./spec")

return function(): (number, { string })
	local library = ReplicatedStorage:WaitForChild("ink") :: any
	return spec({
		ink = require(library),
		Numbers = require(library.Numbers),
		SeededRandom = require(library.SeededRandom),
		SimpleJson = require(library.SimpleJson),
		Text = require(library.Text),
	})
end
