--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Source positions are one-based. Keep newlines inside block comments so
-- diagnostics continue to refer to the original file.
local Source = {}

export type Location = { file: string?, line: number }
export type Line = { file: string?, line: number, text: string }
-- "Author" is for the TODO notes in a story.
export type Severity = "Error" | "Warning" | "Author"
export type Options = {
	-- The name of the main file in messages
	sourceFilename: string?,
	-- Record visits to all knots, stitches, choices and gathers, also when the
	-- story never asks for them
	countAllVisits: boolean?,
	-- Gets the errors, warnings and TODO notes
	errorHandler: ((message: string, severity: Severity) -> ())?,
	-- Finds and reads the files of INCLUDE. `ResolveInkFilename` returns a path
	-- or key, and `LoadInkFileContents` the ink source for it.
	fileHandler: {
		ResolveInkFilename: (self: any, name: string) -> string,
		LoadInkFileContents: (self: any, filename: string) -> string,
	}?,
}

local function diagnostic(at: Location, message: string, severity: Severity): string
	local file = if at.file then `'{at.file}' ` else ""
	local prefix = if severity == "Author" then "TODO" else string.upper(severity)
	return `{prefix}: {file}line {at.line}: {message}`
end

function Source.fail(at: Location, message: string): never
	error(diagnostic(at, message, "Error"), 0)
end

function Source.report(options: Options, at: Location, message: string, severity: Severity)
	if options.errorHandler then
		options.errorHandler(diagnostic(at, message, severity), severity)
	end
end

function Source.trim(text: string): string
	local first = string.find(text, "%S")
	if first == nil then
		return ""
	end
	local last = #text
	while last > first and string.match(string.sub(text, last, last), "%s") do
		last -= 1
	end
	return string.sub(text, first, last)
end

local function stripComments(input: string): string
	local text = string.gsub(string.gsub(input, "^\239\187\191", ""), "\r\n", "\n")
	local out = {}
	local start = 1
	while true do
		local pos = string.find(text, "/[/*]", start)
		if not pos then
			break
		end
		table.insert(out, string.sub(text, start, pos - 1))
		if string.sub(text, pos + 1, pos + 1) == "/" then
			start = string.find(text, "[\r\n]", pos + 2) or #text + 1
		else
			local finish = string.find(text, "*/", pos + 2, true) or #text + 1
			local _, lines = string.gsub(string.sub(text, pos, finish), "\n", "")
			table.insert(out, string.rep("\n", lines))
			start = finish + 2
		end
	end
	table.insert(out, string.sub(text, start))
	return table.concat(out)
end

-- Find the matching unescaped delimiter. Delimiters can be nested inside
-- text, tags and interpolated strings.
function Source.close(text: string, start: number, at: Location): number
	local open = string.sub(text, start, start)
	local close = if open == "{"
		then "}"
		elseif open == "[" then "]"
		elseif open == "(" then ")"
		else '"'
	local depth = 1
	local pos = start + 1
	while pos <= #text do
		local ch = string.sub(text, pos, pos)
		if ch == "\\" then
			pos += 1
		elseif ch == close then
			depth -= 1
			if depth == 0 then
				return pos
			end
		elseif ch == open then
			depth += 1
			if depth > 128 then
				Source.fail(at, "Nesting is too deep")
			end
		elseif ch == "{" or (ch == '"' and open == "(") then
			pos = Source.close(text, pos, at)
		end
		pos += 1
	end
	return Source.fail(at, `Expected closing '{close}'`)
end

-- A physical newline inside braces belongs to a branch, not the outer line.
function Source.lines(text: string, at: Location): { Line }
	local lines: { Line } = {}
	local pos, line = 1, at.line
	while pos <= #text do
		local start = pos
		local here = { file = at.file, line = line }
		while pos <= #text do
			local ch = string.sub(text, pos, pos)
			if ch == "\n" then
				break
			end
			if ch == "{" then
				pos = Source.close(text, pos, here)
			elseif ch == "\\" and string.sub(text, pos + 1, pos + 1) ~= "\n" then
				pos += 1
			end
			pos += 1
		end
		local raw = string.sub(text, start, pos - 1)
		local _, count = string.gsub(raw, "\n", "")
		local body = string.gsub(raw, "^[ \t]+", "")
		if body ~= "" then
			table.insert(lines, { file = at.file, line = line, text = body })
		end
		line += count + 1
		pos += 1
	end
	return lines
end

-- Ink places knots from included files after the including story's knots.
-- The file handler is supplied by the host. Only the source strings reach
-- the parser.
function Source.read(text: string, options: Options): { Line }
	local seen: { [string]: boolean } = {}
	local function read(input: string, file: string?, depth: number): { Line }
		local result: { Line } = {}
		local flows: { Line } = {}
		local lines = Source.lines(stripComments(input), { file = file, line = 1 })
		for _, line in lines do
			local name = string.match(line.text, "^INCLUDE%s+(.+)")
			if not name then
				table.insert(result, line)
				continue
			end
			local handler = options.fileHandler
			if not handler then
				return Source.fail(line, "INCLUDE requires a file handler")
			end
			local resolved, path = pcall(function()
				return handler:ResolveInkFilename(Source.trim(name))
			end)
			if not resolved or type(path) ~= "string" then
				return Source.fail(line, `Could not resolve include '{name}'`)
			end
			if seen[path] or depth >= 64 then
				return Source.fail(line, `Recursive INCLUDE of '{path}'`)
			end
			local ok, contents = pcall(function()
				return handler:LoadInkFileContents(path)
			end)
			if not ok or type(contents) ~= "string" then
				return Source.fail(line, `Could not load include '{path}'`)
			end
			seen[path] = true
			local target = result
			for _, child in read(contents, path, depth + 1) do
				if string.sub(child.text, 1, 1) == "=" then
					target = flows
				end
				table.insert(target, child)
			end
			seen[path] = nil
			table.insert(result, { file = file, line = line.line, text = "\n" })
		end
		table.move(flows, 1, #flows, #result + 1, result)
		return result
	end
	if options.sourceFilename then
		seen[options.sourceFilename] = true
	end
	return read(text, options.sourceFilename, 0)
end

return Source
