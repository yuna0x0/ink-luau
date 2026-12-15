--!strict

-- All tests. The runner passes the modules in, because their location differs
-- between runtimes.

local api = require("./api")
local authoring = require("./authoring")
local compiler = require("./compiler")
local conformance = require("./conformance")
local harness = require("./harness")
local numbers = require("./numbers")

export type Modules = { ink: any, Numbers: any, SeededRandom: any, Text: any }

return function(modules: Modules): (number, { string })
	local t = harness.new()
	numbers(modules, t)
	api(modules.ink, t)
	authoring(modules.ink, t)
	compiler(modules.ink, t)
	conformance(modules.ink, t)
	return t.finish()
end
