--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Runs the tests when the test place is started. Build it with
-- `rojo build test.project.json -o test.rbxl`, open it in Studio and press Run.

local ServerScriptService = game:GetService("ServerScriptService")

local run = require(ServerScriptService:WaitForChild("tests"):WaitForChild("roblox")) :: any

local start = os.clock()
local passed, failures = run()

for _, failure in failures do
	warn(`FAIL {failure}`)
end
print(
	string.format("ink tests: %d passed, %d failed, %.1f s", passed, #failures, os.clock() - start)
)
