--!strict

-- Plays the recorded stories, and compares the result with the record of the
-- official runtime.

local harness = require("./harness")
local trace = require("./trace")

type Case = { name: string, input: { number }, story: string, expected: string }

local function check(ink: any, case: Case)
	local actual, problem = trace(ink, case.story, case.input)
	local expected = string.gsub(case.expected, "^story unchanged", function()
		return `story {case.story}`
	end)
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
	for _, cases in require("./data/cases") :: any do
		for _, case in cases do
			t.test(`case {case.name}`, function()
				check(ink, case)
			end)
		end
	end
end
