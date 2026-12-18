--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Language = require(script.Parent.core.Language)
local Project = require(script.Parent.core.Project)
local ProjectDialog = require(script.Parent.ProjectDialog)
local Storage = require(script.Parent.Storage)

type Request = ProjectDialog.Request

-- Restoring a draft never attaches it to a folder. Bind only after a successful save.
return function(
	sourceName: string?,
	show: (Request) -> (),
	save: (string, Storage.Revision?) -> string?
): string?
	local naming: (string) -> Request
	local function overwrite(target: Storage.Revision): Request
		return {
			title = Language.text("overwriteTitle"),
			body = target.name,
			warning = Language.text("overwriteWarning"),
			confirm = Language.text("overwrite"),
			danger = true,
			alternative = { label = Language.text("saveAs"), request = naming(target.name) },
			submit = function()
				return save(target.name, target)
			end,
		}
	end
	function naming(initial: string): Request
		return {
			title = Language.text("save"),
			body = Language.text("saveProject"),
			confirm = Language.text("saveAction"),
			initial = initial,
			submit = function(input)
				local name = Project.trimName(input or "")
				local problem, target = Storage.saveTarget(name)
				if problem then
					return problem
				elseif target then
					return overwrite(target)
				end
				return save(name, nil)
			end,
		}
	end

	local name = Project.trimName(sourceName or "")
	local invalid, target = Storage.saveTarget(name)
	if invalid then
		local request = naming(name)
		if invalid == Language.text("updateFirst") then
			request.body = invalid
		end
		show(request)
	elseif target then
		show(overwrite(target))
	else
		return save(name, nil)
	end
	return nil
end
