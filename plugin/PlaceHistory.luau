--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local History = game:GetService("ChangeHistoryService")
local PlaceHistory = {}

export type Changes = {
	libraries: boolean?,
	starter: boolean?,
	projects: boolean?,
	files: boolean?,
}

-- Listen to the place history, separate from Undo in a focused text editor.
-- Combine relevant changes and catch up once when a hidden widget opens again.
function PlaceHistory.watch(widget: LayerCollector, refresh: (Changes) -> ())
	local pending: Changes = {}
	local scheduled, waiting, alive = false, false, true
	local function schedule()
		if not alive or scheduled or not widget.Enabled or not waiting then
			return
		end
		scheduled = true
		task.delay(0.05, function()
			scheduled = false
			if not alive or not widget.Enabled then
				return
			end
			local changes = pending
			pending = {}
			waiting = false
			refresh(changes)
		end)
	end
	local function changed(name: string)
		if name == "InkLibraries" then
			pending.libraries = true
		elseif
			name == "InkSetup"
			or name == "InkRemoveStarter"
			or name == "InkDebug"
			or name == "InkStoryLink"
		then
			pending.starter = true
		elseif name == "InkSave" or name == "InkRenameProject" or name == "InkDeleteProject" then
			pending.projects = true
		elseif name == "InkSaveFile" or name == "InkUpdateProject" then
			pending.files = true
		else
			return
		end
		waiting = true
		schedule()
	end
	local undo = History.OnUndo:Connect(changed)
	local redo = History.OnRedo:Connect(changed)
	local enabled = widget:GetPropertyChangedSignal("Enabled"):Connect(schedule)
	local function stop()
		alive = false
		undo:Disconnect()
		redo:Disconnect()
		enabled:Disconnect()
	end
	return stop, function()
		changed("InkLibraries")
	end
end

return PlaceHistory
