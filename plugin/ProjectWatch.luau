--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local ProjectWatch = {}

export type Watch = {
	-- Watch this project folder from now on, or none.
	follow: (Folder?) -> (),
	stop: () -> (),
}

-- Watch the stored copy of the open project for changes made outside the
-- editor, such as a file sync tool or an edit in Explorer. Changes made close
-- together are combined, and a hidden widget catches up once when it opens
-- again. `refresh` returns false while the editor cannot take the change, and
-- is then called again.
function ProjectWatch.new(widget: LayerCollector, refresh: () -> boolean): Watch
	local folder: Folder? = nil
	local tree: { RBXScriptConnection } = {}
	local watched: { [Instance]: { RBXScriptConnection } } = {}
	local scheduled, waiting, alive = false, false, true
	local function schedule()
		if not alive or scheduled or not waiting or not widget.Enabled then
			return
		end
		scheduled = true
		task.delay(0.1, function()
			scheduled = false
			if not alive or not waiting or not widget.Enabled then
				return
			end
			waiting = false
			if not refresh() then
				waiting = true
				schedule()
			end
		end)
	end
	local function changed()
		waiting = true
		schedule()
	end
	local function attach(instance: Instance)
		local list = { instance:GetPropertyChangedSignal("Name"):Connect(changed) }
		if instance:IsA("StringValue") then
			table.insert(list, instance:GetPropertyChangedSignal("Value"):Connect(changed))
		end
		watched[instance] = list
	end
	local function detach(instance: Instance)
		local list = watched[instance]
		if list then
			watched[instance] = nil
			for _, connection in list do
				connection:Disconnect()
			end
		end
	end
	local function release()
		for _, connection in tree do
			connection:Disconnect()
		end
		table.clear(tree)
		for instance in table.clone(watched) do
			detach(instance)
		end
	end
	local function follow(target: Folder?)
		if target == folder then
			return
		end
		release()
		folder = target
		waiting = false
		if not target then
			return
		end
		attach(target)
		for _, instance in target:GetDescendants() do
			attach(instance)
		end
		table.insert(
			tree,
			target.DescendantAdded:Connect(function(instance)
				attach(instance)
				changed()
			end)
		)
		table.insert(
			tree,
			target.DescendantRemoving:Connect(function(instance)
				detach(instance)
				changed()
			end)
		)
		table.insert(tree, target.AttributeChanged:Connect(changed))
		table.insert(tree, target.AncestryChanged:Connect(changed))
	end
	local enabled = widget:GetPropertyChangedSignal("Enabled"):Connect(schedule)
	return {
		follow = follow,
		stop = function()
			alive = false
			enabled:Disconnect()
			release()
			folder = nil
		end,
	}
end

return ProjectWatch
