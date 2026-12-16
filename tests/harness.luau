--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- A small test harness that works in every Luau runtime.

export type Harness = {
	test: (name: string, body: () -> ()) -> (),
	equal: (actual: any, expected: any) -> (),
	same: (actual: { any }?, expected: { any }) -> (),
	throws: (messagePart: string, body: () -> ()) -> (),
	finish: () -> (number, { string }),
}

local function quote(value: any): string
	return if type(value) == "string" then string.format("%q", value) else tostring(value)
end

return {
	new = function(): Harness
		local passed = 0
		local failures: { string } = {}

		local function equal(actual: any, expected: any)
			if actual ~= expected then
				error(`expected {quote(expected)}, got {quote(actual)}`, 2)
			end
		end

		return {
			test = function(name, body)
				local ok, problem = pcall(body)
				if ok then
					passed += 1
				else
					table.insert(failures, `{name}: {problem}`)
				end
			end,

			equal = equal,

			-- Compares two arrays.
			same = function(actual, expected)
				if actual == nil then
					error("expected an array, got nil", 2)
				end
				if #actual ~= #expected then
					error(`expected {#expected} elements, got {#actual}`, 2)
				end
				for i, value in expected do
					if actual[i] ~= value then
						error(`element {i}: expected {quote(value)}, got {quote(actual[i])}`, 2)
					end
				end
			end,

			-- Errors have to reach the game as strings.
			throws = function(messagePart, body)
				local ok, problem = pcall(body)
				if ok then
					error(`expected an error with {quote(messagePart)}`, 2)
				elseif type(problem) ~= "string" then
					error(`expected the error to be a string, got {type(problem)}`, 2)
				elseif not string.find(problem, messagePart, 1, true) then
					error(`expected an error with {quote(messagePart)}, got {quote(problem)}`, 2)
				end
			end,

			finish = function()
				return passed, failures
			end,
		}
	end,
}
