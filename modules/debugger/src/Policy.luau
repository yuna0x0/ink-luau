--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Policy = {}

-- The panel is limited to Studio servers without a story store.
function Policy.panel(studio: boolean, server: boolean, store: any, mode: any): boolean
	return studio and server and store == nil and (mode == "View" or mode == "Edit")
end

-- Lists, divert targets and multi-line strings are read-only.
function Policy.valid(current: any, value: any): boolean
	if type(current) ~= type(value) then
		return false
	end
	if type(value) == "boolean" then
		return true
	end
	if type(value) == "number" then
		return math.abs(value) <= 3.4028234663852886e38
	end
	if type(value) ~= "string" then
		return false
	end
	return #value <= 1024 and not string.find(value, "[%z\1-\31\127]") and utf8.len(value) ~= nil
end

-- The displayed value can change before an edit reaches the server.
function Policy.apply(server: any, player: Player, name: string, shown: any, value: any): boolean
	if not server:CanEditVariables(player) then
		return false
	end
	local story = server:GetStory(player)
	if not story then
		return false
	end
	local vars = story.variablesState
	if vars[name] ~= shown or not Policy.valid(shown, value) then
		return false
	end
	vars[name] = value
	return true
end

return Policy
