--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local stdio = require("@lune/stdio")

local Strings = require("./dependencies").Strings

return function(args: { string })
	local input, output = args[1], args[2]
	if not input or not output or #args > 2 then
		stdio.ewrite("Usage: ink-luau strings story.ink.json strings.csv\n")
		process.exit(1)
	end

	local function quote(text: string): string
		return '"' .. string.gsub(text, '"', '""') .. '"'
	end

	-- Splits CSV into rows of fields.
	local function parse(text: string): { { string } }
		local rows, row, field = {}, {}, {}
		local quoted = false
		local at = 1
		local function endField()
			table.insert(row, table.concat(field))
			field = {}
		end
		local function endRow()
			endField()
			if #row > 1 or row[1] ~= "" then
				table.insert(rows, row)
			end
			row = {}
		end
		while at <= #text do
			local char = string.sub(text, at, at)
			if char == '"' then
				-- Two quotes in a quoted field are one quote of the text.
				if quoted and string.sub(text, at + 1, at + 1) == '"' then
					table.insert(field, '"')
					at += 1
				else
					quoted = not quoted
				end
			elseif not quoted and char == "," then
				endField()
			elseif not quoted and char == "\n" then
				endRow()
			elseif quoted or char ~= "\r" then
				table.insert(field, char)
			end
			at += 1
		end
		endRow()
		return rows
	end

	-- The columns that a translator filled in stay as they are.
	local header = { "Key", "Source", "Context", "Example" }
	local existing: { [string]: { [string]: string } } = {}
	if fs.isFile(output) then
		local rows = parse(fs.readFile(output))
		local names = table.remove(rows, 1) or {}
		if not table.find(names, "Key") or not table.find(names, "Source") then
			stdio.ewrite(`{output} is not a translation table. Nothing was written.\n`)
			process.exit(1)
		end
		for _, name in names do
			if not table.find(header, name) then
				table.insert(header, name)
			end
		end
		for _, row in rows do
			local fields = {}
			for index, name in names do
				fields[name] = row[index] or ""
			end
			existing[fields.Key] = fields
		end
	end

	local entries, problems = Strings.collect(serde.decode("json", fs.readFile(input)).root)
	local function format(fields: { [string]: string }): string
		local row = {}
		for index, name in header do
			row[index] = quote(fields[name] or "")
		end
		return table.concat(row, ",")
	end
	local names = table.clone(header)
	for index, name in names do
		names[index] = quote(name)
	end
	local rows = { table.concat(names, ",") }
	for _, entry in entries do
		local fields = existing[entry.key] or {}
		existing[entry.key] = nil
		if fields.Source and fields.Source ~= entry.source then
			stdio.ewrite(`{entry.key}: The source text changed. Check its translations.\n`)
		end
		fields.Key, fields.Source = entry.key, entry.source
		table.insert(rows, format(fields))
	end
	-- A key that the story no longer has stays in the table, so that its
	-- translations are not lost.
	local unused = {}
	for key in existing do
		table.insert(unused, key)
	end
	table.sort(unused)
	for _, key in unused do
		table.insert(rows, format(existing[key]))
		stdio.ewrite(`{key}: The story does not use this key.\n`)
	end
	fs.writeFile(output, table.concat(rows, "\n") .. "\n")
	for _, problem in problems do
		stdio.ewrite(problem .. "\n")
	end
	print(`{#entries} texts, {#problems} problems: {output}`)
	if #problems > 0 then
		process.exit(1)
	end
end
