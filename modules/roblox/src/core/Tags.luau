--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Tags with a value, such as `# speaker: Captain`.

local Tags = {}

-- The part before the first colon in lower case, and the rest. A tag without
-- a colon has an empty value.
function Tags.parse(tag: string): (string, string)
	local key, value = string.match(tag, "^%s*([^:]-)%s*:%s*(.-)%s*$")
	if key and value then
		return string.lower(key), value
	end
	return string.lower(string.match(tag, "^%s*(.-)%s*$") or tag), ""
end

-- The value of the first tag with this key
function Tags.find(tags: { string }, wanted: string): string?
	for _, tag in tags do
		local key, value = Tags.parse(tag)
		if key == wanted then
			return value
		end
	end
	return nil
end

return Tags
