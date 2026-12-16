--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editor = require("./Editor")
local Navigation = {}
export type Target = { file: string, line: number }
export type Section = { name: string, kind: string, line: number }

-- Keep the outline in source order, even while the project does not compile.
function Navigation.outline(doc: Editor.Document): { Section }
	local sections: { Section } = {}
	for i, row in doc.rows do
		local sym = row.symbol
		if
			sym
			and (
				sym.kind == "Knot"
				or sym.kind == "Stitch"
				or sym.kind == "Function"
				or sym.kind == "External"
			)
		then
			table.insert(sections, { name = sym.name, kind = sym.kind, line = i })
		end
	end
	return sections
end

local function reference(row: Editor.Row, col: number): (string?, boolean)
	if row.block then
		return nil, false
	end
	local text = string.match(row.text, "^(.-)//") or row.text
	if col > #text then
		return nil, false
	end
	local path = string.match(text, "^%s*INCLUDE%s+(.-)%s*$")
	if path then
		return string.match(path, "[^/\\]+$"), true
	end
	local token = "[%w_.\128-\255]"
	local left = string.sub(text, 1, col)
	local right = string.sub(text, col + 1)
	local prefix = string.match(left, token .. "*$") or ""
	local suffix = string.match(right, "^" .. token .. "*") or ""
	local before = string.sub(left, 1, #left - #prefix)
	local word = string.gsub(prefix .. suffix, "%.*$", "")
	if word == "" or string.find(word, "%.%.") then
		return nil, false
	end
	if
		string.find(before, "%->%s*$")
		or string.find(before, "<%-%s*$")
		or string.find(before, "{[^}]*$")
		or string.match(text, "^%s*~")
		or string.match(text, "^%s*%u+%s+[%w_\128-\255]+%s*=")
	then
		return word, false
	end
	return nil, false
end

-- Resolve an include or an ink reference. Prefer the current knot's stitches
-- and labels, then project declarations. Leave ambiguous references alone.
function Navigation.resolve(
	docs: { [string]: Editor.Document },
	file: string,
	cursor: number
): Target?
	local doc = docs[file]
	if not doc then
		return nil
	end
	local line, col = Editor.position(doc, cursor)
	local name, include = reference(doc.rows[line], col)
	if not name then
		return nil
	end
	if include then
		return if docs[name] then { file = name, line = 1 } else nil
	end
	local scope, stitch = "", ""
	for i = 1, line do
		local sym = doc.rows[i].symbol
		if sym and (sym.kind == "Knot" or sym.kind == "Function") then
			scope, stitch = sym.name, ""
		elseif sym and sym.kind == "Stitch" then
			stitch = sym.name
		end
	end
	local best = 0
	local target: Target? = nil
	for filename, data in docs do
		local parent, part = "", ""
		for i, row in data.rows do
			local sym = row.symbol
			if not sym then
				continue
			end
			local kind = sym.kind
			local nested = kind == "Stitch" or kind == "Label" or kind == "Temporary"
			if kind == "Knot" or kind == "Function" then
				parent, part = sym.name, ""
			elseif kind == "Stitch" then
				part = sym.name
			end
			local score = 0
			if nested then
				if
					kind ~= "Temporary"
					and (
						name == parent .. "." .. sym.name
						or (kind == "Label" and name == parent .. "." .. part .. "." .. sym.name)
					)
				then
					score = 3
				elseif file == filename and scope == parent and name == sym.name then
					if kind == "Stitch" or part == "" then
						score = 4
					elseif part == stitch then
						score = 5
					end
				end
			elseif name == sym.name then
				score = if kind == "External" then 1 else 2
			end
			if score > best then
				best = score
				target = { file = filename, line = i }
			elseif score == best and score > 0 then
				target = nil
			end
		end
	end
	return target
end

return Navigation
