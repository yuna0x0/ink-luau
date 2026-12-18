--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Runs the tests outside Roblox: `lune run tests/run` or `luau tests/run.luau`.

local spec = require("./spec")

local passed, failures = spec({
	ink = require("../modules/ink/src"),
	Numbers = require("../modules/ink/src/Numbers"),
	SeededRandom = require("../modules/ink/src/SeededRandom"),
	SimpleJson = require("../modules/ink/src/SimpleJson"),
	Text = require("../modules/ink/src/Text"),
})

for _, failure in failures do
	print(`FAIL {failure}`)
end
print(`{passed} passed, {#failures} failed`)

if #failures > 0 then
	error("tests failed", 0)
end
