--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Formats this build can read without converting story content or player state.
local Compatibility = {}

-- Can the runtime load this compiled ink format?
function Compatibility.story(version: number): boolean
	return type(version) == "number" and version % 1 == 0 and version >= 18 and version <= 21
end

-- Is this a known player save format? Preserve unknown saves for a newer reader.
function Compatibility.save(version: number): boolean
	return type(version) == "number" and version % 1 == 0 and version >= 8 and version <= 10
end

return table.freeze(Compatibility)
