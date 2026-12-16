--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Reads a story that the Studio plugin saved, usually from
-- `ServerStorage.InkStories`.

local Stories = {}

-- The compiled story as JSON
function Stories.read(project: Instance): string
	local compiled = project:FindFirstChild("Compiled")
	if not compiled or not compiled:IsA("StringValue") then
		error(`{project:GetFullName()} has no compiled ink story. Save it with the ink plugin.`, 2)
	end
	-- A long text goes on in values named "2", "3" and so on.
	local parts = { compiled.Value }
	for i = 2, #compiled:GetChildren() + 1 do
		local part = compiled:FindFirstChild(tostring(i))
		if not part or not part:IsA("StringValue") then
			error(`{compiled:GetFullName()} is incomplete.`, 2)
		end
		parts[i] = part.Value
	end
	return table.concat(parts)
end

return Stories
