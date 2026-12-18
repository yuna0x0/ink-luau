--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Run the real server callbacks with a controllable store and scheduler.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local ink = require("../../modules/ink/src")

local function resume(thread, ...)
	local ok, result = coroutine.resume(thread, ...)
	assert(ok, tostring(result))
	return result
end
local function spawn(callback, ...)
	local thread = coroutine.create(callback)
	resume(thread, ...)
	return thread
end
local function signal()
	local event = {}
	function event:Connect(callback)
		self.fire = callback
		return {
			Disconnect = function()
				self.fire = nil
			end,
		}
	end
	return event
end
local players = {
	PlayerAdded = signal(),
	PlayerRemoving = signal(),
	GetPlayers = function()
		return {}
	end,
}
local remote = { OnServerEvent = signal() }
function remote:FireClient(player, turn)
	player.turn = turn
end
local guid = 0
local app = {
	Players = players,
	HttpService = {
		GenerateGUID = function()
			guid += 1
			return tostring(guid)
		end,
		JSONDecode = function(_, data)
			return serde.decode("json", data)
		end,
	},
	RunService = { Heartbeat = signal() },
}
function app:GetService(name)
	return self[name]
end
function app:BindToClose(close)
	self.close = close
end
local components = {
	ink = ink,
	core = {
		GroupSave = require("../../modules/roblox/src/core/GroupSave"),
		Session = require("../../modules/roblox/src/core/Session"),
		Saves = require("../../modules/roblox/src/core/Saves"),
		Limiter = require("../../modules/roblox/src/core/Limiter"),
	},
	FindFirstChild = function()
		return nil
	end,
}
local Server = luau.load(fs.readFile("modules/roblox/src/Server.luau"), {
	environment = {
		game = app,
		script = { Parent = components },
		Instance = {
			new = function()
				return remote
			end,
		},
		task = { spawn = spawn, wait = coroutine.yield },
		require = function(m)
			return m
		end,
	},
})()

-- A delayed UI click must not consume the next turn, even with a valid index.
local function checkClient()
	local sent, stops = {}, 0
	local localPlayer = { CharacterRemoving = signal() }
	local died = signal()
	localPlayer.Character = {
		FindFirstChildOfClass = function()
			return { Health = 100, Died = died }
		end,
	}
	players.LocalPlayer = localPlayer
	local incoming = signal()
	local outbound = {
		OnClientEvent = incoming,
		FireServer = function(_, id, choice)
			table.insert(sent, { id, choice })
		end,
	}
	components.WaitForChild = function(_, name)
		assert(name == "Conversation", "Unexpected remote")
		return outbound
	end
	local Client = luau.load(fs.readFile("modules/roblox/src/Client.luau"), {
		environment = {
			game = app,
			script = { Parent = components },
			require = function(m)
				return m
			end,
		},
	})()
	local client = Client.new({
		onStop = function()
			stops += 1
		end,
		onTurn = function(turn)
			table.clear(turn.choices)
		end,
	})
	local function show(id)
		incoming.fire(
			{ id = id, lines = {}, choices = { { index = 1 }, { index = 2 } } },
			localPlayer.Character
		)
	end
	assert(not client:CanChoose(1), "Choice before a turn")
	show(6)
	show(7)
	for _, bad in { 0, -1, 3, 1.5, 0 / 0, math.huge, "1", true, {} } do
		assert(not client:CanChoose(bad), "Invalid choice accepted")
		client:Choose(bad)
	end
	client:Choose(1, 6)
	assert(#sent == 0 and client:CanChoose(2, 7), "Stale click consumed the new turn")
	client:Choose(2, 7)
	client:Choose(2, 7)
	assert(
		#sent == 1 and sent[1][1] == 7 and sent[1][2] == 2 and not client:CanChoose(2),
		"Duplicate or incorrect choice"
	)
	show(8)
	client:Choose(1)
	assert(#sent == 2 and sent[2][1] == 8, "Single argument choice failed")
	show(9)
	incoming.fire({ id = 10, lines = {}, choices = {} })
	assert(not client:CanChoose(1), "Final line still offers choices")
	show(11)
	died.fire()
	assert(not client:CanChoose(1) and stops == 1, "Death did not stop the client")
	show(12)
	localPlayer.CharacterRemoving.fire(localPlayer.Character)
	assert(not client:CanChoose(1) and stops == 2, "Despawn did not stop the client")
	show(13)
	incoming.fire(nil)
	assert(not client:CanChoose(1) and stops == 3, "Stop event left choices active")
	show(14)
	client:Disconnect()
	assert(
		not client:CanChoose(1) and not incoming.fire and not died.fire,
		"Disconnected client still listening"
	)
end
checkClient()

local data = {}
local pause = false
local errors = {}
local ready = {}
local server = Server.new({
	story = fs.readFile("example/ferry.ink.json"),
	store = {
		UpdateAsync = function(_, key, change)
			if pause then
				pause = false
				coroutine.yield()
			end
			local updated = change(data[key])
			if updated then
				data[key] = updated
			end
		end,
	},
	onError = function(message)
		table.insert(errors, message)
	end,
	onReady = function(player)
		ready[player] = true
	end,
})
local function join(id)
	local player = { UserId = id, Parent = players }
	local loading = spawn(players.PlayerAdded.fire, player)
	return player, loading
end
local function leave(player)
	local thread = spawn(players.PlayerRemoving.fire, player)
	player.Parent = nil
	return thread
end
local function tick()
	for _ = 1, 10 do
		app.RunService.Heartbeat.fire()
	end
end
local function buy(player)
	assert(server:CanEditVariables(player), "Idle story should allow edits")
	assert(server:Start(player, "clerk"), "Clerk unavailable")
	assert(not server:CanEditVariables(player), "Story is evaluating")
	tick()
	assert(server:CanEditVariables(player), "Story is waiting for a choice")
	local id = player.turn.id
	remote.OnServerEvent.fire(player, id, 1)
	assert(not server:CanEditVariables(player), "Choice is evaluating")
	remote.OnServerEvent.fire(player, id, 1)
	tick()
	local vars = server:GetStory(player).variablesState
	assert(vars.balance == 2 and vars.ticket, "Expected exactly one purchase")
end

assert(server:UsesStore())
local observed = {}
local disconnect = server:ObserveStory(function(player, id)
	table.insert(observed, { player, id })
end)
local first = join(1)
assert(server:IsReady(first), "No ready story after load")
buy(first)
assert(
	observed[1][1] == first and not observed[1][2] and observed[2][2] ~= nil and ready[first],
	"Missing ready or turn"
)
disconnect()
disconnect()
local count = #observed
local owner = data["1"].lock.owner
pause = true
local release = leave(first)
local second, loading = join(1)
assert(
	not server:CanEditVariables(first) and not server:CanEditVariables(second),
	"Rejoin accepted edits before loading"
)
assert(
	not server:IsReady(first) and not server:IsReady(second),
	"Departed or waiting player marked ready"
)
assert(
	not ready[second] and not server:Start(second, "clerk"),
	"The rejoin bypassed the previous release"
)
resume(release)
resume(loading)
assert(ready[second] and data["1"].lock.owner ~= owner, "A rejoin reused the old lock")
assert(#observed == count, "Listener was not disconnected")
assert(server:IsReady(second), "Player did not become ready after release")
local state = server:GetStory(second).variablesState
assert(state.balance == 2 and state.ticket, "Rejoin lost the ticket or balance")

local nearby = true
assert(server:StartInteraction(second, function()
	return nearby
end, "captain"))
tick()
local stale = second.turn.id
nearby = false
remote.OnServerEvent.fire(second, stale, 2)
assert(not second.turn and not server:IsTalking(second), "The player moved out of range")
assert(server:Start(second, "captain"))
tick()
remote.OnServerEvent.fire(second, stale, 2)
assert(
	state.ticket and state.trips == 0 and second.turn.id ~= stale,
	"A stale choice changed inventory"
)
remote.OnServerEvent.fire(second, second.turn.id, 2)
leave(second)
local third = join(1)
state = server:GetStory(third).variablesState
assert(state.ticket and state.trips == 0 and state.balance == 2, "An unfinished trip was charged")
assert(server:Start(third, "captain"))
tick()
local trip = third.turn.id
remote.OnServerEvent.fire(third, trip, 2)
server:Save(third)
tick()
remote.OnServerEvent.fire(third, trip, 2)
assert(not state.ticket and state.trips == 1 and state.balance == 5, "Incorrect boarding result")
assert(
	data["1"].data and string.find(data["1"].data.state, '"trips":1', 1, true),
	"Early save lost a turn"
)

-- A final save must wait for an earlier, slower autosave and then win.
local fourth, timer = join(5)
pause = true
resume(timer)
buy(fourth)
local queued = leave(fourth)
assert(coroutine.status(queued) == "suspended", "An exit raced its autosave")
resume(timer)
resume(queued)
local nextVisit = join(5)
local after = server:GetStory(nextVisit).variablesState
assert(after.ticket and after.balance == 2, "Autosave overwrote the final save")
leave(nextVisit)

pause = true
local gone, late = join(2)
leave(gone)
resume(late)
assert(not ready[gone] and not data["2"], "A late load claimed a departed player's save")
assert(#errors == 0, table.concat(errors, "\n"))

local future = { state = '{"inkSaveVersion":999}', lines = {} }
data["3"] = { version = 1, data = future }
local newer = join(3)
assert(not server:IsReady(newer), "Future save was marked ready")
assert(not server:CanEditVariables(newer), "Future save allowed edits")
leave(newer)
assert(
	not ready[newer] and data["3"].data == future and not data["3"].lock,
	"Unknown save overwritten"
)
assert(
	#errors == 1 and string.find(errors[1], "Unsupported ink save version", 1, true),
	"Unknown save not reported"
)

pause = true
local last, loadingLast = join(4)
local close = spawn(app.close)
assert(
	not server:IsReady(last) and not server:IsReady(third),
	"Closing server reported a ready story"
)
assert(coroutine.status(close) == "suspended", "Shutdown skipped an in-flight load")
resume(loadingLast)
resume(close)
assert(
	coroutine.status(close) == "dead" and not data["1"].lock and not ready[last],
	"Shutdown left a session"
)
print(
	"Disconnect, fast rejoin, range, replay, interrupted purchase, pending save, future save and shutdown passed."
)

-- The harness reuses the same simulated services for each fresh server.
local function groupedTests()
	assert(
		Server.validId("市場 👩🏽‍🚀") and not Server.validId("bad\0name"),
		"Unicode or control in story ID"
	)
	local records = {}
	local writes = 0
	local failures = {}
	local store = {
		UpdateAsync = function(_, key, change)
			local nextRecord = change(records[key])
			if nextRecord then
				writes += 1
				records[key] = nextRecord
			end
		end,
	}
	local function compile(coins)
		return ink.Compiler
			.new(
				`VAR coins = {coins}\nBalance \{coins\}\n+ [Pay]\n    ~ coins -= 1\n    Paid\n    -> END`
			)
			:Compile()
			:ToJson()
	end
	local quest, shop = compile(5), compile(9)
	local function configure()
		return {
			stories = { Quest = { story = quest }, Shop = { story = shop, saveVersion = 2 } },
			onError = function(message)
				table.insert(failures, message)
			end,
			store = store,
		}
	end
	for _, bad in
		{
			{ stories = {} },
			{ stories = { [""] = { story = quest } } },
			{ stories = { A = { story = quest, store = store } } },
			{ stories = { A = { story = quest, saveVersion = 0 } } },
			{ stories = { A = { story = quest } }, store = store, legacyStory = "B" },
		}
	do
		assert(not pcall(Server.group, bad), "Bad configuration accepted")
	end
	local options = configure()
	local group = Server.group(options)
	local a, b = group.Quest, group.Shop
	local one = join(100)
	local other = join(101)
	assert(
		writes == 2 and a:UsesStore() and b:UsesStore() and a:IsReady(one) and b:IsReady(one),
		"Expected one lock per player"
	)
	local function coins(handle, p)
		return handle:GetStory(p).variablesState.coins
	end
	assert(
		coins(a, one) == 5 and coins(b, one) == 9 and coins(a, other) == 5,
		"Shared player state"
	)
	local nested
	a:GetStory(one).onChoosePathString = function()
		nested = b:Start(one)
		error("Rejected path")
	end
	assert(not pcall(a.Start, a, one, "redirect") and nested == false, "Reentrant story start")
	a:GetStory(one).onChoosePathString = nil
	assert(a:Start(one) and not b:Start(one) and b:Start(other), "Concurrent dialogue guard")
	tick()
	local old = one.turn.id
	assert(a:IsTalking(one) and not b:IsTalking(one), "Wrong foreground story")
	b:Stop(one)
	assert(one.turn and not b:Start(one), "Second story took over a prompt")
	a:Stop(one)
	assert(not one.turn and b:Start(one), "Could not switch stories")
	tick()
	local current = one.turn.id
	assert(current > old and one.turn.lines[1].text == "Balance 9", "Reused a delivery ID")
	remote.OnServerEvent.fire(one, old, 1)
	tick()
	assert(b:IsTalking(one) and coins(b, one) == 9, "Replayed choice changed another story")
	remote.OnServerEvent.fire(one, current, 1)
	remote.OnServerEvent.fire(one, current, 1)
	a:Save(one)
	tick()
	assert(
		coins(a, one) == 5 and coins(b, one) == 8 and coins(b, other) == 9,
		"Choice escaped its story"
	)
	assert(writes == 3, "Group saved more than once")
	assert(records["100"].data.stories.Shop.version == 2, "Missing story version")
	leave(one)
	local saved = records["100"].data
	assert(not records["100"].lock and saved.stories.Quest.id == "Quest", "Missing ID or lock leak")
	one = join(100)
	assert(coins(a, one) == 5 and coins(b, one) == 8 and not b:Start(one), "Ended story reset")
	assert(a:Start(one), "Could not resume")
	tick()
	assert(one.turn.choices[1].text == "Pay", "Lost suspended choice")
	remote.OnServerEvent.fire(one, one.turn.id, 1)
	leave(one)
	one = join(100)
	assert(coins(a, one) == 5 and coins(b, one) == 8, "Disconnect completed an unfinished choice")
	leave(one)
	leave(other)
	assert(#failures == 0, table.concat(failures, "\n"))
	local function blocked(value)
		local failureCount = #failures
		records["102"] = { version = 1, data = value }
		local p = join(102)
		assert(not a:IsReady(p) and not b:IsReady(p), "Part of an invalid group went live")
		leave(p)
		assert(
			#failures == failureCount + 1
				and records["102"].data == value
				and not records["102"].lock,
			"Bad group save was replaced or kept locked"
		)
	end
	local slots = saved.stories
	blocked(slots.Shop.data)
	for _, lines in
		{ { [2] = { text = "Hi", tags = {} } }, { { text = "Hi", tags = { wrong = "bad" } } } }
	do
		blocked({
			groupVersion = 1,
			stories = {
				Quest = {
					id = "Quest",
					version = 1,
					data = { state = slots.Quest.data.state, lines = lines },
				},
			},
		})
	end
	blocked({ groupVersion = 2, stories = slots })
	blocked({ groupVersion = 1, stories = {} })
	blocked({ groupVersion = 1, stories = { Quest = slots.Shop } })
	blocked({ groupVersion = 1, stories = { Retired = slots.Quest } })
	blocked({
		groupVersion = 1,
		stories = {
			Quest = slots.Quest,
			Shop = { id = "Shop", version = 3, data = slots.Shop.data },
		},
	})
	blocked({
		groupVersion = 1,
		stories = {
			Quest = slots.Quest,
			Shop = {
				id = "Shop",
				version = 2,
				data = { state = '{"inkSaveVersion":999}', lines = {} },
			},
		},
	})
	-- A legacy server must reject grouped data without replacing it.
	local oldServer = Server.new({ story = quest, store = store, onError = options.onError })
	local before = records["100"].data
	local wrong = join(100)
	assert(
		not oldServer:IsReady(wrong) and records["100"].data == before and not records["100"].lock,
		"Single story accepted grouped data"
	)
	leave(wrong)
	local original = join(103)
	oldServer:GetStory(original).variablesState.coins = 37
	leave(original)
	local migration = configure()
	migration.legacyStory = "Quest"
	local upgraded = Server.group(migration)
	local imported = join(103)
	assert(
		coins(upgraded.Quest, imported) == 37 and coins(upgraded.Shop, imported) == 9,
		"Migration targeted another story"
	)
	leave(imported)
	assert(records["103"].data.groupVersion == 1, "Not upgraded")
	local added = configure()
	added.stories.Extra = { story = quest }
	local expanded = Server.group(added)
	local restored = join(103)
	assert(
		coins(expanded.Quest, restored) == 37 and coins(expanded.Extra, restored) == 5,
		"New story reset existing state"
	)
	app.close()
	assert(
		not records["103"].lock and records["103"].data.stories.Extra,
		"Shutdown failed to save the group"
	)
	print("Grouped stories, late choices, checkpoints, migration and rejected saves passed.")
end
groupedTests()
