--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local stdio = require("@lune/stdio")

local Encoding = require("./encoding")
local ink = require("./dependencies").ink

return function(args: { string })
	local usage = "Usage: ink-luau compile [-c] [-o output.json] story.ink"

	local function fail(message: string): never
		stdio.ewrite(message .. "\n")
		process.exit(1)
	end

	local count = false
	local input: string? = nil
	local output: string? = nil
	local i = 1
	while i <= #args do
		local arg = args[i]
		if arg == "-h" or arg == "--help" then
			print(usage)
			print(
				"  -c, --count-all-visits   Count visits to all knots, stitches, choices and gathers"
			)
			print(
				"  -o PATH                  Output path (default: input path with .json appended)"
			)
			process.exit(0)
		elseif arg == "-c" or arg == "--count-all-visits" then
			count = true
		elseif arg == "-o" and not output and args[i + 1] then
			i += 1
			output = args[i]
		elseif input or string.sub(arg, 1, 1) == "-" then
			fail(usage)
		else
			input = arg
		end
		i += 1
	end
	if not input then
		fail(usage)
	end
	local filename = input :: string
	local destination = output or filename .. ".json"
	local directory = string.match(filename, "^.*[/\\]") or ""

	-- All includes are relative to the main file. Resolve dot segments before
	-- checking for repeated files in the compiler.
	local function resolve(_: any, path: string): string
		assert(
			not string.find(path, "^[/\\]") and not string.find(path, ":"),
			"Expected a relative path"
		)
		local parts = {}
		for part in string.gmatch(path, "[^/\\]+") do
			if part == ".." then
				assert(#parts > 0, "Include outside the story directory")
				table.remove(parts)
			elseif part ~= "." then
				table.insert(parts, part)
			end
		end
		assert(#parts > 0, "Expected a filename")
		return directory .. table.concat(parts, "/")
	end

	-- Accept the encodings the official compiler reads. A file in another one
	-- stops the build, since its text would reach the story damaged.
	local function read(path: string): string
		local text = Encoding.decode(fs.readFile(path))
		if not text or string.find(text, "\0", 1, true) then
			error(`ERROR: '{path}' is not UTF-8, or UTF-16 or UTF-32 with a byte order mark`, 0)
		end
		return text
	end

	local function compile()
		local source = read(filename)
		local story = ink.Compiler
			.new(source, {
				sourceFilename = filename,
				countAllVisits = count,
				fileHandler = {
					ResolveInkFilename = resolve,
					LoadInkFileContents = function(_, path: string)
						return read(path)
					end,
				},
				errorHandler = function(message: string)
					stdio.ewrite(message .. "\n")
				end,
			})
			:Compile()
		if not story then
			process.exit(1)
		end
		if destination == filename or string.match(string.lower(destination), "%.ink$") then
			fail("Refusing to overwrite an ink source file")
		end
		fs.writeFile(destination, story:ToJson())
	end

	local ok, problem = pcall(compile)
	if not ok then
		fail(tostring(problem))
	end
end
