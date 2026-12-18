--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Collects the texts with a `# loc: key` tag from a compiled story, for a
-- translation table.

local Tags = require("./Tags")

export type Entry = { key: string, source: string }

-- `plain` is false if the text has logic that a single source text cannot show.
type Text = { text: string, tags: { string }, tag: string?, plain: boolean }
type Walk = { entries: { Entry }, sources: { [string]: string }, problems: { string } }

local Strings = {}

local function newText(): Text
	return { text = "", tags = {}, plain = true }
end

local function append(target: Text, text: string)
	if target.tag then
		target.tag ..= text
	else
		target.text ..= text
	end
end

local function include(target: Text, other: Text)
	target.text ..= other.text
	table.move(other.tags, 1, #other.tags, #target.tags + 1, target.tags)
	target.plain = target.plain and other.plain
end

local function finish(walk: Walk, line: Text)
	local key = Tags.find(line.tags, "loc")
	if not key then
		return
	end
	local source = string.gsub(string.match(line.text, "^%s*(.-)%s*$") or "", "%s+", " ")
	local function problem(message: string)
		table.insert(walk.problems, `{key}: {message}`)
	end
	if not line.plain then
		problem("The text has logic other than a plain variable, so it has no single source text.")
		return
	end
	local arguments = {}
	for _, tag in line.tags do
		local name = string.match(tag, "^%s*[Aa]rg%s+([^:]-)%s*:")
		if name then
			arguments[name] = true
		end
	end
	for name in string.gmatch(source, "{(.-)}") do
		if not arguments[name] then
			problem(`Add the tag "# arg {name}: \{{name}}" to pass the variable to translations.`)
		end
	end
	local known = walk.sources[key]
	if not known then
		walk.sources[key] = source
		table.insert(walk.entries, { key = key, source = source })
	elseif known ~= source then
		problem(`The key is used for two texts: "{known}" and "{source}".`)
	end
end

-- Reads the expression at `at` and returns the position after it. One that
-- prints a variable becomes `{name}`.
local function readExpression(content: { any }, at: number, last: number, target: Text): number
	local depth = 1
	local prints = false
	local stop = at
	while depth > 0 and stop < last do
		stop += 1
		local item = content[stop]
		if item == "ev" then
			depth += 1
		elseif item == "/ev" then
			depth -= 1
		elseif item == "out" and depth == 1 then
			prints = true
		end
	end
	if prints then
		local variable = content[at + 1]
		local name = if type(variable) == "table" then variable["VAR?"] else nil
		if name and stop == at + 3 then
			append(target, `\{{name}}`)
		elseif not target.tag then
			target.plain = false
		end
	end
	return stop + 1
end

-- Reads an element that is text, a tag or an expression. Returns the position
-- after it, or nil for another element.
local function readText(content: { any }, at: number, last: number, target: Text): number?
	local item = content[at]
	if item == "#" then
		target.tag = ""
	elseif item == "/#" then
		table.insert(target.tags, target.tag or "")
		target.tag = nil
	elseif item == "<>" then
		target.plain = false
	elseif item == "ev" then
		return readExpression(content, at, last, target)
	elseif type(item) == "string" and string.sub(item, 1, 1) == "^" then
		append(target, string.sub(item, 2))
	else
		return nil
	end
	return at + 1
end

local function readAll(content: { any }, from: number, last: number): Text
	local text = newText()
	local at = from
	while at <= last do
		local item = content[at]
		local after = readText(content, at, last, text)
		if not after and type(item) == "table" and #item > 0 then
			-- The compiler marks where a choice returns to with `[{"#n":"$r1"}]`.
			text.plain = text.plain and type(item[1]) == "table" and item[1]["#n"] ~= nil
		end
		at = after or at + 1
	end
	return text
end

-- The text of a choice is between "str" and "/str", in front of the choice
-- point. Text before the brackets is in the container "s", because the choice
-- and the line after it share it. `starts` gets that text by the name of the
-- content of the choice.
local function readChoices(
	walk: Walk,
	content: { any },
	last: number,
	named: { [string]: any },
	starts: { [string]: Text }
)
	-- The strings of the current expression. A condition can have some as well,
	-- after the ones of the text.
	local strings: { { from: number, last: number } } = {}
	local from: number? = nil
	local nested = 0
	local shared: { any }? = named.s
	for at = 1, last do
		local item = content[at]
		if item == "ev" and not from then
			strings = {}
		elseif item == "str" then
			if from then
				nested += 1
			else
				from = at + 1
			end
		elseif item == "/str" and from then
			if nested > 0 then
				nested -= 1
			else
				table.insert(strings, { from = from, last = at - 1 })
				from = nil
			end
		elseif type(item) == "table" and type(item["*"]) == "string" then
			local flags = item.flg or 0
			local text = newText()
			local start: Text? = nil
			-- Text before the brackets, and text in them
			local count = bit32.extract(flags, 1) + bit32.extract(flags, 2)
			for index = 1, math.min(count, #strings) do
				local part = strings[index]
				local divert = content[part.from]
				if type(divert) == "table" and divert["->"] == ".^.s" and shared then
					start = readAll(shared, 1, #shared)
					include(text, start :: Text)
				else
					include(text, readAll(content, part.from, part.last))
				end
			end
			finish(walk, text)
			local name = string.match(item["*"], "[^%.]+$")
			if name and start then
				starts[name] = start
			end
			strings = {}
		end
	end
end

-- Whether a conditional or a sequence is part of a line. The content of one that
-- has lines of its own starts with a line break.
local function isInline(container: { any }): boolean
	local named = container[#container]
	if type(named) == "table" and #named == 0 then
		for name, part in named :: any do
			if name == "b" or string.match(tostring(name), "^s%d+$") then
				return part[1] ~= "\n" and part[2] ~= "\n"
			end
		end
	end
	return false
end

-- `start` is the text before the brackets if this is the content of a choice.
-- `outer` has those texts for the choices of the container around this one.
local function walkContainer(walk: Walk, content: { any }, start: Text?, outer: { [string]: Text }?)
	-- The last element has the named parts. A null there can be missing.
	local last = #content
	local named: { [string]: any } = {}
	local final = content[last]
	if type(final) == "table" and #final == 0 and not (final["->"] or final["*"]) then
		named = final
		last -= 1
	end

	local starts: { [string]: Text } = {}
	readChoices(walk, content, last, named, outer or starts)

	local line = newText()
	local at = 1
	while at <= last do
		local item = content[at]
		local after = readText(content, at, last, line)
		if item == "\n" then
			finish(walk, line)
			line = newText()
		elseif type(item) == "table" then
			local target = item["->"]
			if start and type(target) == "string" and string.match(target, "%.s$") then
				include(line, start)
			elseif #item > 0 then
				line.plain = line.plain and not isInline(item)
				walkContainer(walk, item, nil, starts)
			end
		end
		at = after or at + 1
	end
	finish(walk, line)

	local names = {}
	for name, part in named do
		if name ~= "s" and type(part) == "table" then
			table.insert(names, name)
		end
	end
	table.sort(names)
	for _, name in names do
		walkContainer(walk, named[name], starts[name], nil)
	end
end

-- `root` is the "root" of the story JSON as plain tables. The problems name
-- the keys that need a change in the story.
function Strings.collect(root: { any }): ({ Entry }, { string })
	local walk: Walk = { entries = {}, sources = {}, problems = {} }
	walkContainer(walk, root, nil, nil)
	return walk.entries, walk.problems
end

return Strings
