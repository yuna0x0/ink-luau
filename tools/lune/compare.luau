--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Compares the port with records of the official runtime, made by
-- tools/reference: `lune run tools/lune/compare <folder>`.

local fs = require("@lune/fs")
local process = require("@lune/process")

local ink = require("../../modules/ink/src")
local trace = require("../../tests/trace")

local function lines(text: string): { string }
	return string.split(text, "\n")
end

-- The part of two long lines around their first difference
local function difference(expected: string, actual: string): string
	local position = 1
	while
		position <= #expected
		and string.byte(expected, position) == string.byte(actual, position)
	do
		position += 1
	end
	local from, to = math.max(1, position - 60), position + 100
	return `    expected {string.sub(expected, from, to)}\n    actual   {string.sub(
		actual,
		from,
		to
	)}`
end

local folder = process.args[1]
local names = fs.readDir(folder)
table.sort(names)

local passed, failed = 0, 0
for _, name in names do
	local case = `{folder}/{name}`
	if not fs.isDir(case) then
		continue
	end
	local input: { number } = {}
	for number in string.gmatch(fs.readFile(`{case}/input.txt`), "%d+") do
		table.insert(input, tonumber(number) :: number)
	end

	local expected = fs.readFile(`{case}/expected.txt`)
	local json = fs.readFile(`{case}/story.json`)
	local actual, problem = trace(function()
		return ink.Story.new(json)
	end, input)
	if actual == expected then
		passed += 1
		continue
	end

	failed += 1
	print(`FAIL {name}`)
	local actualLines = lines(actual)
	for i, line in lines(expected) do
		if actualLines[i] ~= line then
			print(`  line {i}`)
			print(difference(line, actualLines[i] or ""))
			break
		end
	end
	if problem then
		print(`    error    {problem}`)
	end
end

print(`{passed} passed, {failed} failed`)
if failed > 0 then
	process.exit(1)
end
