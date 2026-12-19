--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Tabs = {}

-- Return the index after removal and the insertion edge in canvas pixels.
function Tabs.drop(widths: { number }, source: number, x: number): (number, number)
	local edge, count = 0, 0
	for i, width in widths do
		local midpoint = edge + width / 2
		if x < midpoint or (x == midpoint and i < source) then
			break
		end
		edge += width
		if i ~= source then
			count += 1
		end
	end
	return count + 1, edge
end

function Tabs.forget(recent: { string }, name: string)
	local at = table.find(recent, name)
	if at then
		table.remove(recent, at)
	end
end

-- Follow reverted renames in one pass, even if two files traded names.
-- Drop tabs for new files that no longer exist.
function Tabs.restore(list: { string }, names: { [string]: string }, files: { [string]: string })
	local seen: { [string]: boolean } = {}
	local write = 1
	for _, current in list do
		local name = names[current] or current
		if files[name] and not seen[name] then
			list[write] = name
			seen[name] = true
			write += 1
		end
	end
	for i = #list, write, -1 do
		table.remove(list, i)
	end
end

function Tabs.visit(open: { string }, recent: { string }, active: string, name: string)
	if name == "" then
		return
	end
	if not table.find(open, name) then
		table.insert(open, (table.find(open, active) or #open) + 1, name)
	end
	Tabs.forget(recent, name)
	table.insert(recent, name)
end

function Tabs.move(open: { string }, name: string, index: number)
	local from = table.find(open, name)
	if from and from ~= index and index >= 1 and index <= #open then
		table.remove(open, from)
		table.insert(open, index, name)
	end
end

return Tabs
