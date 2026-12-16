--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- An error in the ink itself, as opposed to a wrong use of the API. While a
-- story is running these are caught and passed to its error handler, so they
-- are thrown as tables that can be told apart from any other error.

export type StoryException = typeof(setmetatable(
	{} :: { message: string },
	{} :: { __tostring: (any) -> string }
))

local metatable = {
	__tostring = function(exception: any): string
		return exception.message
	end,
}

local StoryException = {}

function StoryException.throw(message: string): never
	error(setmetatable({ message = message }, metatable))
end

function StoryException.is(value: any): boolean
	return type(value) == "table" and getmetatable(value) == metatable
end

return StoryException
