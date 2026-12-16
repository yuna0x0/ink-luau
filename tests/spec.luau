--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- All tests. The runner passes the modules in, because their location differs
-- between runtimes.

local api = require("./api")
local authoring = require("./authoring")
local compiler = require("./compiler")
local conformance = require("./conformance")
local harness = require("./harness")
local numbers = require("./numbers")
local session = require("./session")

export type Modules = { ink: any, Numbers: any, SeededRandom: any, SimpleJson: any, Text: any }

return function(modules: Modules): (number, { string })
	local t = harness.new()
	numbers(modules, t)
	api(modules.ink, t)
	authoring(modules.ink, t)
	compiler(modules.ink, t)
	conformance(modules.ink, t)
	session(modules, t)
	return t.finish()
end
