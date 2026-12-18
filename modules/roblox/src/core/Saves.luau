--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Saved data with a lock, so that only one server works with a player's save.
-- The store needs `UpdateAsync` with the behaviour of a Roblox data store.

export type Store = {
	UpdateAsync: (self: any, key: string, change: (any) -> ...any) -> ...any,
}
export type Host = {
	-- Different for every server
	owner: string,
	-- Seconds, the same on every server
	now: () -> number,
	wait: (number) -> (),
}
export type Saves = {
	store: Store,
	host: Host,
	busy: { [string]: boolean },
	expires: { [string]: number },
}

type Lock = { owner: string, time: number }
type Record = { version: number, data: any, lock: Lock?, releasedBy: string? }

local Saves = {}

-- The lock of a server that stopped without releasing it expires after this
-- time. Save more often than that.
Saves.LOCK_SECONDS = 150

local VERSION = 1
local ATTEMPTS = 5
local RETRY_SECONDS = 5

function Saves.new(store: Store, host: Host): Saves
	return { store = store, host = host, busy = {}, expires = {} }
end

-- One request at a time for a key. A player who leaves and returns to the same
-- server gets what was saved on leaving.
local function exclusive(saves: Saves, key: string, body: () -> (boolean, any)): (boolean, any)
	while saves.busy[key] do
		saves.host.wait(0.1)
	end
	saves.busy[key] = true
	local ok, result, detail = pcall(body)
	saves.busy[key] = nil
	if not ok then
		error(result, 0)
	end
	return result :: any, detail
end

-- Calls the store, and again after a failed request.
local function update(saves: Saves, key: string, change: (any) -> ...any): (boolean, string?)
	local problem = ""
	for attempt = 1, ATTEMPTS do
		local ok, message = pcall(function()
			saves.store:UpdateAsync(key, change)
		end)
		if ok then
			return true, nil
		end
		problem = tostring(message)
		if attempt < ATTEMPTS then
			saves.host.wait(attempt)
		end
	end
	return false, problem
end

-- Locks the save and returns its data, nil if there is none. Waits while
-- another server holds the lock. On failure nothing has been changed, and the
-- key must not be saved.
function Saves.load(
	saves: Saves,
	key: string,
	userIds: { number },
	active: (() -> boolean)?
): (boolean, any)
	return exclusive(saves, key, function(): (boolean, any)
		local host = saves.host
		local live = active or function()
			return true
		end
		local giveUp = host.now() + Saves.LOCK_SECONDS + 2 * RETRY_SECONDS
		while true do
			if not live() then
				return false, "The player left."
			end
			local status, data = "", nil :: any
			local stamp = 0
			local ok, problem = update(saves, key, function(old: Record?): ...any
				status, data = "", nil
				if old ~= nil and (type(old) ~= "table" or old.version ~= VERSION) then
					status = "The save has an unknown format."
					return nil
				end
				local lock = if old then old.lock else nil
				if
					lock
					and lock.owner ~= host.owner
					and host.now() - lock.time < Saves.LOCK_SECONDS
				then
					status = "locked"
					return nil
				end
				if not live() and (not lock or lock.owner ~= host.owner) then
					status = "The player left."
					return nil
				end
				stamp = host.now()
				data = if old then old.data else nil
				return {
					version = VERSION,
					data = data,
					lock = { owner = host.owner, time = stamp },
				},
					userIds
			end)
			if not ok then
				return false, problem
			elseif status == "" then
				saves.expires[key] = stamp + Saves.LOCK_SECONDS
				return true, data
			elseif status ~= "locked" then
				return false, status
			elseif host.now() >= giveUp then
				return false, "Another server still uses the save."
			end
			host.wait(RETRY_SECONDS)
		end
	end)
end

-- Stores what `produce` returns and renews the lock, or gives it up with
-- `release`. Fails without writing if another server has the lock by now.
function Saves.save(
	saves: Saves,
	key: string,
	userIds: { number },
	produce: () -> any,
	release: boolean
): (boolean, string?)
	return exclusive(saves, key, function(): (boolean, any)
		local host = saves.host
		local data = produce()
		local lost = false
		-- A release may have committed before the request timed out. Acknowledge
		-- that release on retry without writing to an unlocked record.
		local attempted = false
		local stamp = 0
		local ok, problem = update(saves, key, function(old: Record?): ...any
			if type(old) ~= "table" or old.version ~= VERSION then
				lost = true
				return nil
			end
			local lock = old.lock
			if not lock or lock.owner ~= host.owner then
				lost = not (release and attempted and not lock and old.releasedBy == host.owner)
				return nil
			end
			lost = false
			attempted = true
			stamp = host.now()
			return {
				version = VERSION,
				data = data,
				lock = if release then nil else { owner = host.owner, time = stamp },
				releasedBy = if release then host.owner else nil,
			},
				userIds
		end)
		if not ok then
			return false, problem
		elseif lost then
			saves.expires[key] = nil
			return false, "Another server took over the save."
		end
		saves.expires[key] = if release then nil else stamp + Saves.LOCK_SECONDS
		return true, nil
	end)
end

-- Stop taking choices before another server can take an expired lock.
function Saves.owns(saves: Saves, key: string): boolean
	local expires = saves.expires[key]
	return expires ~= nil and saves.host.now() < expires - 5
end

return Saves
