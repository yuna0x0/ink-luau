--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Runs the tests in the Luau CLI and lists the lines of modules/ink/src/ that no test
-- reaches: `lune run tools/lune/coverage`.

local fs = require("@lune/fs")
local process = require("@lune/process")

local result = process.exec("luau", { "--coverage", "tests/run.luau" })
if not result.ok then
	print(result.stdout .. result.stderr)
	process.exit(1)
end
local report = fs.readFile("coverage.out")
fs.removeFile("coverage.out")

-- The same line can appear several times, once for each time it was compiled.
local hits: { [string]: { [number]: number } } = {}
local current: { [number]: number }? = nil
for line in string.gmatch(report, "[^\n]+") do
	local file = string.match(line, "^SF:(.+)$")
	if file then
		local name = string.match(file, "modules/ink/src/(.+)$")
		current = if name then hits[name] or {} else nil
		if name and current then
			hits[name] = current
		end
	elseif current then
		local number, count = string.match(line, "^DA:(%d+),(%d+)")
		if number and count then
			local position = tonumber(number) :: number
			current[position] = math.max(current[position] or 0, tonumber(count) :: number)
		end
	end
end

local names = {}
for name in hits do
	table.insert(names, name)
end
table.sort(names)

local allCovered, allLines = 0, 0
for _, name in names do
	local source = string.split(fs.readFile(`modules/ink/src/{name}`), "\n")
	local covered, total = 0, 0
	local missed = {}
	for i, text in source do
		local count = hits[name][i]
		if count then
			total += 1
			if count > 0 then
				covered += 1
			else
				table.insert(missed, `    {i}: {text}`)
			end
		end
	end
	allCovered += covered
	allLines += total
	print(string.format("%-22s %5.1f%%  %d of %d", name, covered / total * 100, covered, total))
	if #missed > 0 then
		print(table.concat(missed, "\n"))
	end
end
print(
	string.format(
		"%-22s %5.1f%%  %d of %d",
		"Total",
		allCovered / allLines * 100,
		allCovered,
		allLines
	)
)
