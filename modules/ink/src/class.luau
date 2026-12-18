--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The official API has both methods and computed properties. This builds a
-- metatable that offers the same: `story:Continue()` is looked up in `methods`,
-- and `story.canContinue` calls the function of that name in `getters`.

type Getters = { [string]: (self: any) -> any }

return function(typeName: string, methods: { [string]: any }, getters: Getters): { [string]: any }
	return {
		__index = function(self: any, key: string): any
			local method = methods[key]
			if method ~= nil then
				return method
			end
			local getter = getters[key]
			if getter ~= nil then
				return getter(self)
			end
			return nil
		end,
		__newindex = function(self: any, key: string, value: any)
			if getters[key] ~= nil then
				error(`{typeName}.{key} is read-only`, 2)
			end
			rawset(self, key, value)
		end,
	}
end
