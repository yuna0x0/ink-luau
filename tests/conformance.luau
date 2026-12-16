--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Plays the recorded stories, and compares the result with the record of the
-- official runtime.

local harness = require("./harness")
local trace = require("./trace")

type Case = { name: string, input: { number }, story: string, expected: string }

local function check(case: Case, newStory: () -> any, source: any?)
	local actual, problem = trace(newStory, case.input)
	local expected = string.gsub(case.expected, "^story unchanged", function()
		return `story {case.story}`
	end)
	if source then
		local lines = string.split(expected, "\n")
		lines[1] = `story {case.story}`
		for i, value in source do
			if type(i) == "number" then
				lines[i] = value
			end
		end
		expected = table.concat(lines, "\n")
	end
	if actual == expected then
		return
	end

	local actualLines = string.split(actual, "\n")
	for i, line in string.split(expected, "\n") do
		local other = actualLines[i] or ""
		if line ~= other then
			local position = 1
			while
				position <= #line
				and string.byte(line, position) == string.byte(other, position)
			do
				position += 1
			end
			local from, to = math.max(1, position - 60), position + 100
			error(
				`line {i}\n  expected {string.sub(line, from, to)}\n  actual   {string.sub(
					other,
					from,
					to
				)}\n  last error: {problem}`,
				0
			)
		end
	end
	error("the record is longer than expected", 0)
end

return function(ink: any, t: harness.Harness)
	local recorded: { [string]: Case } = {}
	for _, cases in require("./data/cases") :: any do
		for _, case in cases do
			recorded[case.name] = case
			t.test(`case {case.name}`, function()
				check(case, function()
					return ink.Story.new(case.story)
				end)
			end)
		end
	end
	local api = require("./data/stories") :: any
	for name, source in require("./data/sources") :: any do
		t.test(`compile {name}`, function()
			local compiler = ink.Compiler.new(source.source, {
				sourceFilename = "story.ink",
				countAllVisits = source.countAllVisits,
				fileHandler = {
					ResolveInkFilename = function(_, path: string)
						return path
					end,
					LoadInkFileContents = function(_, path: string)
						return source[path]
					end,
				},
			})
			local case = recorded[name]
			if case then
				-- Each trace starts with the compiled JSON and then plays the
				-- in-memory story directly, without a JSON round trip.
				check(case, function()
					return compiler:Compile()
				end, source)
			else
				t.equal(compiler:Compile():ToJson(), source.expected or api[string.sub(name, 5)])
			end
		end)
	end
end
