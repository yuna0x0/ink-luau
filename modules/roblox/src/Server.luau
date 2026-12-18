--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- One connection and save lock per player. Only the foreground story takes input.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ink = require(script.Parent.ink)
local GroupSave = require(script.Parent.core.GroupSave)
local Limiter = require(script.Parent.core.Limiter)
local Saves = require(script.Parent.core.Saves)
local Session = require(script.Parent.core.Session)

-- A data store or an adapter with the same UpdateAsync contract.
export type Store = Saves.Store
export type Turn = Session.Turn
export type Line = Session.Line
export type Choice = Session.Choice

export type Options = {
	-- The compiled story as JSON
	story: string,
	-- Binds functions and observers to the story of a player. Runs again with a
	-- new story after a failed turn, so do not keep the story.
	setup: ((player: Player, story: ink.Story) -> ())?,
	-- Where to keep the stories of the players, such as a data store. Without
	-- it they are lost when the player leaves.
	store: Store?,
	-- The player's story is loaded.
	onReady: ((player: Player) -> ())?,
	-- The player was sent a turn.
	onTurn: ((player: Player, turn: Turn) -> ())?,
	-- The conversation is over.
	onEnd: ((player: Player) -> ())?,
	-- Errors and warnings of the story, and failed saves. Default: `warn`.
	onError: ((message: string, player: Player) -> ())?,
}

-- A group uses one store for all stories. Increment saveVersion when an old
-- save needs migration before it can run with a new story. Defaults to 1.
export type GroupStory = Options & { saveVersion: number? }

export type GroupOptions = {
	-- Each key is a permanent story ID. Set store on the group only.
	stories: { [string]: GroupStory },
	-- One record per player for the whole group.
	store: Store?,
	-- The ID that owns existing single-story saves. Omit to reject them.
	legacyStory: string?,
	-- Errors loading or saving the whole group. Default: warn.
	onError: ((message: string, player: Player) -> ())?,
}

type Entry = {
	player: Player,
	limiter: Limiter.Limiter,
	sessions: { [string]: Session.Session },
	active: string?,
	starting: boolean?,
	serial: number,
	saves: Saves.Saves?,
	saving: boolean,
	pending: boolean,
	afterTurn: boolean,
	check: (() -> boolean)?,
	character: Model?,
	talking: boolean,
}

type Host = {
	members: { [string]: Server },
	versions: { [string]: number }?,
	legacyStory: string?,
	onError: ((string, Player) -> ())?,
	store: Store?,
	remote: RemoteEvent,
	closing: boolean,
	loading: number,
	entries: { [Player]: Entry },
	leaving: number,
}

type ServerData = {
	_id: string,
	_host: Host,
	_options: Options,
	_observers: { [() -> ()]: (Player, number?) -> () },
}

-- For all stories together
local MILLISECONDS_PER_FRAME = 4
local SAVE_SECONDS = 60
local REQUESTS_PER_SECOND = 5
local REQUEST_BURST = 10

local Server = {}
local methods = {}
methods.__index = methods

export type Server = typeof(setmetatable({} :: ServerData, methods))

-- Story handles keyed by their permanent IDs.
export type Group = { [string]: Server }

local function report(host: Host, player: Player, message: string, id: string?)
	local onError = host.onError
	if id then
		onError = host.members[id]._options.onError or onError
		if host.versions then
			message = `{id}: {message}`
		end
	end
	if onError then
		task.spawn(onError, message, player)
	else
		warn(`ink, {player.Name}: {message}`)
	end
end

local function notify(self: Server, player: Player, turnId: number?)
	if not next(self._observers) then
		return
	end
	for _, observer in table.clone(self._observers) do
		task.spawn(observer, player, turnId)
	end
end

local function notifyEnd(host: Host, entry: Entry)
	local id = entry.active
	if not id then
		return
	end
	-- A cancelled line may still be settling. Keep its place until it stops.
	if entry.sessions[id].status ~= "running" then
		entry.active = nil
	end
	if entry.talking then
		entry.talking = false
		entry.check = nil
		entry.character = nil
		local member = host.members[id]
		if member._options.onEnd then
			task.spawn(member._options.onEnd, entry.player)
		end
		if host.entries[entry.player] == entry then
			notify(member, entry.player, nil)
		end
	end
end

-- Saves ---------------------------------------------------------------------

local function keyOf(player: Player): string
	return tostring(player.UserId)
end

local function owns(entry: Entry): boolean
	return not entry.saves or Saves.owns(entry.saves, keyOf(entry.player))
end

local function snapshot(host: Host, entry: Entry): any
	local versions = host.versions
	if not versions then
		return Session.checkpoint(entry.sessions[""])
	end
	local states = {}
	for id, session in entry.sessions do
		states[id] = Session.checkpoint(session)
	end
	return GroupSave.write(states, versions)
end

-- Release the last complete turn. Saving must never finish a purchase after exit.
local function persist(host: Host, entry: Entry, release: boolean)
	local saves = entry.saves
	if not saves or not next(entry.sessions) then
		return
	end
	local player = entry.player
	if not release then
		if host.entries[player] ~= entry then
			return
		end
		if entry.saving then
			entry.pending = true
			return
		end
		entry.saving = true
	end
	local final = if release then snapshot(host, entry) else nil
	repeat
		if not release then
			entry.pending = false
		end
		local ok, saved, problem = pcall(
			Saves.save,
			saves,
			keyOf(player),
			{ player.UserId },
			function()
				return final or snapshot(host, entry)
			end,
			release
		)
		if not ok or not saved then
			report(host, player, `Could not save: {if ok then problem else saved}`)
			break
		end
	until release or not entry.pending or host.entries[player] ~= entry
	if not release then
		entry.saving = false
	end
end

local function load(host: Host, entry: Entry)
	local player = entry.player
	local function active(): boolean
		return not host.closing and host.entries[player] == entry
	end
	local saves = entry.saves
	local data: any = nil
	if saves then
		local loaded, result = Saves.load(saves, keyOf(player), { player.UserId }, active)
		if not loaded then
			if active() then
				report(host, player, `Could not load: {result}`)
			end
			return
		end
		data = result
	end
	local ok, problem = pcall(function()
		if not active() then
			return
		end
		local states: { [string]: any }
		if host.versions then
			states = GroupSave.read(data, host.versions, host.legacyStory)
		else
			assert(
				data == nil or (data.groupVersion == nil and data.stories == nil),
				"Expected a single story save"
			)
			states = { [""] = data }
		end
		for id, state in states do
			local format = HttpService:JSONDecode(state.state).inkSaveVersion
			assert(
				type(format) == "number" and ink.Compatibility.save(format),
				`Unsupported ink save version {id}`
			)
		end
		local sessions = {}
		for id, member in host.members do
			local options = member._options
			local session = Session.new(function()
				local story = ink.Story.new(options.story)
				if options.setup and active() then
					options.setup(player, story)
				end
				return story
			end, function(message)
				report(host, player, message, id)
			end)
			if not active() or not owns(entry) then
				return
			end
			if states[id] then
				Session.load(session, states[id])
			end
			sessions[id] = session
		end
		-- Publish all stories together. A failed load must never save defaults.
		if active() and owns(entry) then
			entry.sessions = sessions
		end
	end)
	if not ok then
		report(host, player, `Could not start the story: {problem}`)
	end
	if saves and not next(entry.sessions) then
		-- Loading or setup can yield past PlayerRemoving. Preserve the original data.
		local released, reason = Saves.save(saves, keyOf(player), { player.UserId }, function()
			return data
		end, true)
		if not released then
			report(host, player, `Could not release the save: {reason}`)
		end
	end
end

local function join(host: Host, player: Player)
	if host.closing or host.entries[player] or player.Parent ~= Players then
		return
	end
	-- A reconnect can reach the same server while the old release is in flight.
	local store = host.store
	local entry: Entry = {
		player = player,
		sessions = {},
		serial = 0,
		limiter = Limiter.new(REQUESTS_PER_SECOND, REQUEST_BURST, os.clock()),
		saves = if store
			then Saves.new(store, {
				owner = HttpService:GenerateGUID(false),
				now = function()
					return os.time()
				end,
				wait = function(seconds: number)
					task.wait(seconds)
				end,
			})
			else nil,
		saving = false,
		pending = false,
		afterTurn = false,
		talking = false,
	}
	host.entries[player] = entry
	host.loading += 1
	local ok, message = pcall(load, host, entry)
	host.loading -= 1
	if not ok then
		report(host, player, `Could not load: {message}`)
		return
	end
	if host.entries[player] ~= entry or not next(entry.sessions) then
		return
	end
	for _, member in host.members do
		if host.entries[player] ~= entry then
			return
		end
		if member._options.onReady then
			task.spawn(member._options.onReady, player)
		end
		notify(member, player, nil)
	end
	while store do
		task.wait(SAVE_SECONDS)
		if host.entries[player] ~= entry then
			break
		end
		persist(host, entry, false)
	end
end

local function leave(host: Host, player: Player)
	local entry = host.entries[player]
	if entry then
		host.entries[player] = nil
		host.leaving += 1
		if entry.active then
			Session.stop(entry.sessions[entry.active])
		end
		notifyEnd(host, entry)
		local ok, problem = pcall(persist, host, entry, true)
		host.leaving -= 1
		if not ok then
			report(host, player, `Could not save: {problem}`)
		end
	end
end

-- Turns ---------------------------------------------------------------------

local function allowed(entry: Entry): boolean
	if not owns(entry) then
		return false
	end
	local character = entry.character
	if character then
		if entry.player.Character ~= character or not character:IsDescendantOf(workspace) then
			return false
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health <= 0 then
			return false
		end
	end
	local check = entry.check
	if check then
		local ok, valid = pcall(check)
		return ok and valid
	end
	return true
end

local function interrupt(host: Host, entry: Entry)
	if entry.active and entry.talking then
		Session.stop(entry.sessions[entry.active])
		host.remote:FireClient(entry.player, nil)
		notifyEnd(host, entry)
	end
end

local function advance(host: Host, entry: Entry, milliseconds: number)
	local id, player = entry.active, entry.player
	if not id or host.entries[player] ~= entry then
		return
	end
	local session = entry.sessions[id]
	local event, problem = Session.step(session, milliseconds)
	if not event or host.entries[player] ~= entry or entry.active ~= id then
		return
	end
	if entry.afterTurn then
		entry.afterTurn = false
		task.spawn(persist, host, entry, false)
	end
	if event == "turn" and entry.talking then
		if not allowed(entry) then
			interrupt(host, entry)
			return
		end
		local member = host.members[id]
		local turn = session.turn :: Turn
		-- Session counters overlap. Allocate every delivery from the player's sequence.
		entry.serial += 1
		turn.id = entry.serial
		host.remote:FireClient(player, turn, entry.character)
		if member._options.onTurn then
			task.spawn(member._options.onTurn, player, turn)
		end
		notify(member, player, turn.id)
		if #turn.choices == 0 and entry.active == id and session.turn == turn then
			notifyEnd(host, entry)
		end
	else
		if event == "failed" then
			host.remote:FireClient(player, nil)
			report(host, player, problem or "", id)
		end
		notifyEnd(host, entry)
	end
end

local function stepAll(host: Host)
	local running: { Entry } = {}
	for _, entry in host.entries do
		if entry.talking and not allowed(entry) then
			interrupt(host, entry)
		end
		local session = entry.active and entry.sessions[entry.active]
		if session and session.status == "running" and not session.stepping then
			table.insert(running, entry)
		end
	end
	for _, entry in running do
		task.spawn(advance, host, entry, MILLISECONDS_PER_FRAME / #running)
	end
end

-- Interface -----------------------------------------------------------------

-- Check an ID for Server.group. Use up to 100 bytes of UTF-8 without control
-- characters or outer spaces. Keep the ID stable when a project is renamed.
function Server.validId(id: string): boolean
	return type(id) == "string"
		and #id > 0
		and #id <= 100
		and utf8.len(id) ~= nil
		and not id:find("[%z\1-\31\127]")
		and not id:find("^ ")
		and not id:find(" $")
end

local function create(options: GroupOptions, grouped: boolean): Group
	if script.Parent:FindFirstChild("Conversation") then
		error("The ink server is running already. Use Server.group for multiple stories.", 3)
	end
	local stories = options.stories
	assert(type(stories) == "table" and next(stories) ~= nil, "Expected at least one story")
	local versions = {}
	for id, definition in stories do
		if grouped then
			assert(Server.validId(id), "Invalid story ID")
			assert(definition.store == nil, "Set store on the group, not on a story")
			local version = if definition.saveVersion == nil then 1 else definition.saveVersion
			assert(
				type(version) == "number"
					and version >= 1
					and version % 1 == 0
					and version <= 2147483647,
				"Expected a positive integer saveVersion"
			)
			versions[id] = version
		end
		ink.Story.new(definition.story)
	end
	if options.legacyStory ~= nil then
		assert(
			options.store and versions[options.legacyStory],
			"legacyStory needs a store and an existing story ID"
		)
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Conversation"
	local host: Host = {
		members = {},
		versions = if grouped then versions else nil,
		legacyStory = options.legacyStory,
		onError = options.onError,
		store = options.store,
		remote = remote,
		closing = false,
		loading = 0,
		entries = {},
		leaving = 0,
	}
	for id, definition in stories do
		host.members[id] = setmetatable(
			{
				_id = id,
				_host = host,
				_options = table.clone(definition),
				_observers = {},
			} :: ServerData,
			methods
		)
	end
	table.freeze(host.members)

	remote.OnServerEvent:Connect(function(player: Player, turn: unknown, index: unknown)
		local entry = host.entries[player]
		if
			entry
			and entry.active
			and entry.talking
			and Limiter.allow(entry.limiter, os.clock())
		then
			if allowed(entry) then
				Session.choose(entry.sessions[entry.active], turn, index)
			else
				interrupt(host, entry)
			end
		end
	end)
	remote.Parent = script.Parent

	RunService.Heartbeat:Connect(function()
		stepAll(host)
	end)
	Players.PlayerAdded:Connect(function(player)
		join(host, player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		leave(host, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(join, host, player)
	end
	game:BindToClose(function()
		host.closing = true
		for player in table.clone(host.entries) do
			task.spawn(leave, host, player)
		end
		while host.leaving > 0 or host.loading > 0 do
			task.wait()
		end
	end)
	return host.members
end

-- Create one story per player. Call once when the server starts.
function Server.new(options: Options): Server
	return create({
		stories = { [""] = options :: GroupStory },
		store = options.store,
		onError = options.onError,
	}, false)[""]
end

-- Run independent stories with one conversation at a time per player.
-- Pass each returned handle to Interaction.bind or call its methods directly.
-- Save on any handle checkpoints the group. A store disables debugging for all.
function Server.group(options: GroupOptions): Group
	return create(options, true)
end

-- True if this server uses a story store, including a custom adapter.
function methods.UsesStore(self: Server): boolean
	return self._host.store ~= nil
end

-- Listen for a player loading a story, receiving a turn or ending a conversation.
-- The second argument is the turn ID for a delivered turn and nil otherwise.
-- Returns a function that stops listening. Existing players are not replayed.
function methods.ObserveStory(self: Server, callback: (Player, number?) -> ()): () -> ()
	local function disconnect()
		self._observers[disconnect] = nil
	end
	self._observers[disconnect] = callback
	return disconnect
end

-- Whether the story is loaded and this server can still use the player's save.
-- Use onReady for the initial load. Start also checks the character and turn.
function methods.IsReady(self: Server, player: Player): boolean
	local entry = self._host.entries[player]
	return not self._host.closing
		and entry ~= nil
		and entry.sessions[self._id] ~= nil
		and owns(entry)
end

-- True while the story is idle or waiting for a choice. Check immediately
-- before editing variables. A change won't rebuild choices already shown.
function methods.CanEditVariables(self: Server, player: Player): boolean
	local entry = self._host.entries[player]
	local session = entry and entry.sessions[self._id]
	return session ~= nil
		and self:IsReady(player)
		and not entry.starting
		and session.status ~= "running"
		and not session.stepping
end

-- The player's story, nil until it is loaded. Read and set its variables with
-- `story.variablesState` while no turn is running, for example in `onTurn`.
function methods.GetStory(self: Server, player: Player): ink.Story?
	local entry = self._host.entries[player]
	return if entry
			and entry.sessions[self._id]
			and owns(entry)
		then entry.sessions[self._id].story
		else nil
end

-- Starts a conversation at a knot or stitch, with arguments for its parameters.
-- Without a path, the story goes on where it was. Returns false if the story is
-- not loaded, is working on a turn, or has nothing left to show.
function methods.Start(self: Server, player: Player, path: string?, ...: any): boolean
	local entry = self._host.entries[player]
	if
		not entry
		or not self:IsReady(player)
		or entry.starting
		or (entry.active and (self._host.versions ~= nil or entry.active ~= self._id))
	then
		return false
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health <= 0 then
		return false
	end
	-- Choosing a path can run user callbacks before the first turn starts.
	entry.starting = true
	local ok, started = pcall(Session.start, entry.sessions[self._id], path, ...)
	entry.starting = nil
	if not ok then
		error(started, 0)
	end
	if not started or self._host.entries[player] ~= entry or not self:IsReady(player) then
		return false
	end
	entry.active = self._id
	entry.character = character
	entry.check = nil
	entry.talking = true
	return true
end

-- Starts a conversation while a server-side condition holds. The check must
-- return immediately. It runs before each choice and while the player talks.
function methods.StartInteraction(
	self: Server,
	player: Player,
	check: () -> boolean,
	path: string?
): boolean
	if self:IsTalking(player) or not check() or not self:Start(player, path) then
		return false
	end
	self._host.entries[player].check = check
	return true
end

-- Ends the conversation and closes it for the player.
function methods.Stop(self: Server, player: Player)
	local entry = self._host.entries[player]
	if not entry or entry.active ~= self._id or not entry.talking then
		return
	end
	self._host.remote:FireClient(player, nil)
	if Session.stop(entry.sessions[self._id]) then
		notifyEnd(self._host, entry)
	end
end

-- Whether the player is in a conversation.
function methods.IsTalking(self: Server, player: Player): boolean
	local entry = self._host.entries[player]
	return entry ~= nil and entry.active == self._id and entry.talking
end

-- Saves now, in addition to the regular saves every minute and when the player
-- leaves.
function methods.Save(self: Server, player: Player)
	local entry = self._host.entries[player]
	if entry and entry.saves then
		if entry.active and entry.sessions[entry.active].status == "running" then
			entry.afterTurn = true
		else
			task.spawn(persist, self._host, entry, false)
		end
	end
end

return Server
