--!strict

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
export type Saves = { store: Store, host: Host, busy: { [string]: boolean } }

type Lock = { owner: string, time: number }
type Record = { version: number, data: any, lock: Lock? }

local Saves = {}

-- The lock of a server that stopped without releasing it expires after this
-- time. Save more often than that.
Saves.LOCK_SECONDS = 150

local VERSION = 1
local ATTEMPTS = 5
local RETRY_SECONDS = 5

function Saves.new(store: Store, host: Host): Saves
	return { store = store, host = host, busy = {} }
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
function Saves.load(saves: Saves, key: string, userIds: { number }): (boolean, any)
	return exclusive(saves, key, function(): (boolean, any)
		local host = saves.host
		local giveUp = host.now() + Saves.LOCK_SECONDS + 2 * RETRY_SECONDS
		while true do
			local status, data = "", nil :: any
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
				data = if old then old.data else nil
				return {
					version = VERSION,
					data = data,
					lock = { owner = host.owner, time = host.now() },
				},
					userIds
			end)
			if not ok then
				return false, problem
			elseif status == "" then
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
		-- A request can fail after it was stored. Trying again must not count
		-- a lock that this save already gave up as lost.
		local saved = false
		local ok, problem = update(saves, key, function(old: Record?): ...any
			local lock = if type(old) == "table" then old.lock else nil
			lost = not (lock and lock.owner == host.owner) and not (saved and not lock)
			if lost then
				return nil
			end
			saved = release
			return {
				version = VERSION,
				data = data,
				lock = if release then nil else { owner = host.owner, time = host.now() },
			},
				userIds
		end)
		if not ok then
			return false, problem
		elseif lost then
			return false, "Another server took over the save."
		end
		return true, nil
	end)
end

return Saves
