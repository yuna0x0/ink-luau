--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local History = game:GetService("ChangeHistoryService")
local Replicated = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local Server = game:GetService("ServerScriptService")
local StorageService = game:GetService("ServerStorage")
local Libraries = require(script.Parent.Libraries)
local Setup = require(script.Parent.PlaceSetup)

local SetupOffer = {}

export type Watch = {
	start: () -> boolean,
	stop: () -> (),
	check: () -> boolean,
}

-- Changes inside this window lead to one update.
local DELAY = 0.1
-- Selected objects whose attributes are followed at one time.
local SELECTED = 32
-- Selected objects inspected to find them.
local INSPECTED = 256
-- Unmarked objects that Undo and Redo can mark again.
local FORMER = 8

local marking = { InkProject = true, InkStarter = true }
local hiding = { InkBackup = true, InkLibrary = true }
local legacyNames = { ferry = true, Server = true, InkRoblox = true }

local function disconnect(list: { RBXScriptConnection })
	for _, connection in list do
		connection:Disconnect()
	end
	table.clear(list)
end

-- Follow Setup.canOffer() while the welcome screen is shown. `start` searches the
-- place once and returns the answer. After that, `changed` reports each new answer.
-- `stop` disconnects everything and cancels a pending update.
--
-- While one marked object hides the shortcut, only that object and its ancestors
-- are followed. While nothing hides it, additions to the searched services, the
-- current selection and recently unmarked objects are followed. An attribute set
-- by a script on any other existing object is found by the next search: after
-- Undo, Redo, an InkStudio recording or the next `start`.
function SetupOffer.watch(changed: (boolean) -> ()): Watch
	local running, offered = false, false
	local marker: Instance? = nil
	local former: { Instance } = {}
	local fixed: { RBXScriptConnection } = {}
	local state: { RBXScriptConnection } = {}
	local picked: { RBXScriptConnection } = {}
	local generation = 0
	local scheduled, search = false, false
	local update: (boolean) -> boolean

	local function schedule(find: boolean)
		search = search or find
		if scheduled or not running then
			return
		end
		scheduled = true
		local current = generation
		task.delay(DELAY, function()
			if current ~= generation then
				return
			end
			scheduled = false
			local find = search
			search = false
			if update(find) then
				changed(offered)
			end
		end)
	end

	local function found(item: Instance)
		if not marker and Libraries.isProjectOrStarter(item) then
			marker = item
			schedule(false)
		end
	end

	local function attribute(item: Instance, name: string)
		if marking[name] then
			found(item)
		elseif hiding[name] then
			schedule(true)
		end
	end

	local function follow(list: { RBXScriptConnection }, item: Instance)
		table.insert(
			list,
			item.AttributeChanged:Connect(function(name)
				attribute(item, name)
			end)
		)
	end

	-- Studio edits attributes on the selection. Limit the work for a large one.
	local function select()
		disconnect(picked)
		local count = 0
		for index, item in Selection:Get() do
			if index > INSPECTED or count == SELECTED then
				break
			end
			if item:IsA("Folder") or item:IsA("BaseScript") or item:IsA("Model") then
				count += 1
				follow(picked, item)
			end
		end
	end

	local function recheck()
		schedule(true)
	end

	local function listen()
		disconnect(state)
		disconnect(picked)
		local example = Setup.legacyExample()
		if example then
			for _, part in example do
				table.insert(state, part:GetPropertyChangedSignal("Name"):Connect(recheck))
			end
		end
		local item = marker
		if item then
			table.insert(
				state,
				item.AttributeChanged:Connect(function(name)
					if marking[name] or hiding[name] then
						recheck()
					end
				end)
			)
			table.insert(state, item.AncestryChanged:Connect(recheck))
			local parent = item.Parent
			while parent and parent ~= game do
				table.insert(
					state,
					parent.AttributeChanged:Connect(function(name)
						if hiding[name] then
							recheck()
						end
					end)
				)
				parent = parent.Parent
			end
			return
		end
		for _, service in Libraries.contentRoots() do
			table.insert(state, service.DescendantAdded:Connect(found))
		end
		for _, earlier in former do
			follow(state, earlier)
		end
		table.insert(state, Selection.SelectionChanged:Connect(select))
		select()
	end

	function update(find: boolean): boolean
		local item = marker
		if item and not Libraries.isProjectOrStarter(item) then
			local known = table.find(former, item)
			if known then
				table.remove(former, known)
			end
			table.insert(former, item)
			if #former > FORMER then
				table.remove(former, 1)
			end
			marker, find = nil, true
		end
		if not marker and find then
			marker = Libraries.findProjectOrStarter()
			-- This answer is newer than any change that asked for a search.
			search = false
		end
		listen()
		local offer = marker == nil and Setup.legacyExample() == nil
		if offer == offered then
			return false
		end
		offered = offer
		return true
	end

	local function stop()
		running, offered = false, false
		generation += 1
		scheduled, search = false, false
		marker = nil
		table.clear(former)
		disconnect(fixed)
		disconnect(state)
		disconnect(picked)
	end

	return {
		start = function()
			if running then
				return offered
			end
			if not RunService:IsEdit() then
				return false
			end
			running = true
			local function legacy(child: Instance)
				if legacyNames[child.Name] then
					schedule(false)
				end
			end
			for _, service in { StorageService, Server, Replicated } do
				table.insert(fixed, service.ChildAdded:Connect(legacy))
				table.insert(fixed, service.ChildRemoved:Connect(legacy))
			end
			table.insert(fixed, History.OnUndo:Connect(recheck))
			table.insert(fixed, History.OnRedo:Connect(recheck))
			table.insert(
				fixed,
				History.OnRecordingFinished:Connect(function(name)
					if string.sub(name, 1, 3) == "Ink" then
						recheck()
					end
				end)
			)
			update(true)
			return offered
		end,
		stop = stop,
		-- Search again now, for a caller that redraws the welcome screen itself.
		check = function()
			if running then
				update(true)
			end
			return offered
		end,
	}
end

return SetupOffer
