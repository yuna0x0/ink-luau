--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Dependencies = {}

-- Skip only leading whitespace and complete Luau comments.
local function skip(source: string, pos: number): number
	while true do
		pos = string.match(source, "^%s*()", pos) :: number
		if string.sub(source, pos, pos + 1) ~= "--" then
			return pos
		end
		local _, start, level = string.find(source, "^%-%-%[(=*)%[", pos)
		local close = if level then "]" .. level .. "]" else "\n"
		local _, stop = string.find(source, close, (start or pos) + 1, true)
		if not stop then
			return #source + 1
		end
		pos = stop + 1
	end
end

-- Resolve simple imports at the start of a server script. Stop at control flow,
-- computed expressions or shadowed globals rather than guessing their meaning.
function Dependencies.usesInteraction(source: string, starterGuard: string?): boolean
	if not string.find(source, "Interaction", 1, true) then
		return false
	end
	local aliases: { [string]: string } = { game = "game" }
	local pos = skip(source, 1)
	if starterGuard and string.sub(source, pos, pos + #starterGuard - 1) == starterGuard then
		pos = skip(source, pos + #starterGuard)
	end
	while pos <= #source do
		local stop = string.find(source, "\n", pos, true) or #source + 1
		local line = string.sub(source, pos, stop - 1)
		local name, expr = string.match(line, "^local%s+([%a_][%w_]*)%s*=%s*(.*)$")
		if name == "require" or name == "game" then
			return false
		end
		local value = string.gsub(expr or line, "%s+$", "")
		value = string.gsub(value, "%s*;$", "")
		value =
			string.gsub(value, "%f[%w_]game%s*:%s*GetService%s*%(%s*(['\"])(%w+)%1%s*%)", "game.%2")
		value = string.gsub(value, ":%s*WaitForChild%s*%(%s*(['\"])([%w_]+)%1%s*%)", ".%2")
		local imported = string.match(value, "^require%s*%(%s*(.-)%s*%)$")
		local base, tail = string.match(imported or value, "^([%a_][%w_]*)([.%w_]*)$")
		if not base or not tail then
			return false
		end
		local path = aliases[base] and aliases[base] .. tail
		if imported and path == "game.ReplicatedStorage.InkRoblox.Interaction" then
			return true
		end
		if not name then
			return false
		end
		aliases[name] = if imported then nil else path
		pos = skip(source, stop)
	end
	return false
end

return Dependencies
