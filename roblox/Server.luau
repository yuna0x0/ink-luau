--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Runs a story for every player on the server, and stores it. Clients get the
-- lines and choices of their own current turn. All they can send is a choice.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ink = require(script.Parent.ink) :: any
local Limiter = require(script.Parent.core.Limiter)
local Saves = require(script.Parent.core.Saves)
local Session = require(script.Parent.core.Session)

export type Turn = Session.Turn
export type Line = Session.Line
export type Choice = Session.Choice

export type Options = {
	-- The compiled story as JSON
	story: string,
	-- Binds functions and observers to the story of a player. Runs again with a
	-- new story after a failed turn, so do not keep the story.
	setup: ((player: Player, story: any) -> ())?,
	-- Where to keep the stories of the players, such as a data store. Without
	-- it they are lost when the player leaves.
	store: Saves.Store?,
	-- The player's story is loaded.
	onReady: ((player: Player) -> ())?,
	-- The player was sent a turn.
	onTurn: ((player: Player, turn: Turn) -> ())?,
	-- The conversation is over.
	onEnd: ((player: Player) -> ())?,
	-- Errors and warnings of the story, and failed saves. Default: `warn`.
	onError: ((message: string, player: Player) -> ())?,
}

type Entry = {
	player: Player,
	limiter: Limiter.Limiter,
	session: Session.Session?,
	-- Whether this server holds the lock of the save
	stored: boolean,
	talking: boolean,
}

type ServerData = {
	_options: Options,
	_remote: RemoteEvent,
	_saves: Saves.Saves?,
	_entries: { [Player]: Entry },
	_leaving: number,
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

local function report(self: Server, player: Player, message: string)
	local onError = self._options.onError
	if onError then
		onError(message, player)
	else
		warn(`ink, {player.Name}: {message}`)
	end
end

local function notifyEnd(self: Server, entry: Entry)
	if entry.talking then
		entry.talking = false
		if self._options.onEnd then
			self._options.onEnd(entry.player)
		end
	end
end

-- Saves ---------------------------------------------------------------------

local function keyOf(player: Player): string
	return tostring(player.UserId)
end

local function persist(self: Server, entry: Entry, release: boolean)
	local saves, session = self._saves, entry.session
	if not saves or not session or not entry.stored then
		return
	end
	local player = entry.player
	local ok, saved, problem = pcall(Saves.save, saves, keyOf(player), { player.UserId }, function()
		if release then
			-- A function of the game can be waiting in the middle of a turn.
			local deadline = os.clock() + 5
			while session.stepping and os.clock() < deadline do
				task.wait()
			end
		else
			-- Let the player see the turn before it is saved.
			while session.status == "running" and self._entries[player] == entry do
				task.wait()
			end
		end
		return Session.save(session)
	end, release)
	if not ok then
		report(self, player, `Could not save: {saved}`)
	elseif not saved then
		report(self, player, `Could not save: {problem}`)
	end
end

local function join(self: Server, player: Player)
	if self._entries[player] then
		return
	end
	local entry: Entry = {
		player = player,
		limiter = Limiter.new(REQUESTS_PER_SECOND, REQUEST_BURST, os.clock()),
		stored = false,
		talking = false,
	}
	self._entries[player] = entry

	local saves = self._saves
	local data: any = nil
	if saves then
		local ok, loaded, result = pcall(Saves.load, saves, keyOf(player), { player.UserId })
		if not ok or not loaded then
			-- Playing from the start would replace the save later.
			report(self, player, `Could not load: {if ok then result else loaded}`)
			return
		end
		data = result
		entry.stored = true
	end

	local ok, problem = pcall(function()
		local options = self._options
		local session = Session.new(function()
			local story = ink.Story.new(options.story)
			if options.setup then
				options.setup(player, story)
			end
			return story
		end, function(message)
			report(self, player, message)
		end)
		if data ~= nil then
			Session.load(session, data)
		end
		entry.session = session
	end)
	local left = self._entries[player] ~= entry
	if not ok then
		report(self, player, `Could not start the story: {problem}`)
	end
	if not ok or left then
		-- Give up the lock and keep the save as it is.
		if saves then
			entry.stored = false
			pcall(Saves.save, saves, keyOf(player), { player.UserId }, function()
				return data
			end, true)
		end
		return
	end
	if self._options.onReady then
		task.spawn(self._options.onReady, player)
	end
	while saves do
		task.wait(SAVE_SECONDS)
		if self._entries[player] ~= entry then
			break
		end
		persist(self, entry, false)
	end
end

local function leave(self: Server, player: Player)
	local entry = self._entries[player]
	if entry then
		self._entries[player] = nil
		self._leaving += 1
		persist(self, entry, true)
		self._leaving -= 1
	end
end

-- Turns ---------------------------------------------------------------------

local function advance(self: Server, entry: Entry, milliseconds: number)
	local session = entry.session :: Session.Session
	local event, problem = Session.step(session, milliseconds)
	local player = entry.player
	if not event or self._entries[player] ~= entry then
		return
	end
	if event == "turn" then
		local turn = session.turn :: Turn
		self._remote:FireClient(player, turn)
		if self._options.onTurn then
			self._options.onTurn(player, turn)
		end
		if #turn.choices == 0 then
			notifyEnd(self, entry)
		end
	else
		if event == "failed" then
			self._remote:FireClient(player, nil)
			report(self, player, problem or "")
		end
		notifyEnd(self, entry)
	end
end

local function stepAll(self: Server)
	local running: { Entry } = {}
	for _, entry in self._entries do
		local session = entry.session
		if session and session.status == "running" and not session.stepping then
			table.insert(running, entry)
		end
	end
	for _, entry in running do
		-- In a thread of its own, so that an error or a wait in a function of
		-- the game does not stop the other stories.
		task.spawn(advance, self, entry, MILLISECONDS_PER_FRAME / #running)
	end
end

-- Interface -----------------------------------------------------------------

-- Call once, when the server starts.
function Server.new(options: Options): Server
	if script.Parent:FindFirstChild("Conversation") then
		error("The ink server is running already.", 2)
	end
	-- Raises an error now if the story is not valid.
	ink.Story.new(options.story)

	local remote = Instance.new("RemoteEvent")
	remote.Name = "Conversation"

	local self: Server = setmetatable({
		_options = options,
		_remote = remote,
		_saves = if options.store
			then Saves.new(options.store, {
				owner = HttpService:GenerateGUID(false),
				now = function()
					return os.time()
				end,
				wait = function(seconds: number)
					task.wait(seconds)
				end,
			})
			else nil,
		_entries = {},
		_leaving = 0,
	}, methods)

	remote.OnServerEvent:Connect(function(player: Player, turn: unknown, index: unknown)
		local entry = self._entries[player]
		if entry and entry.session and Limiter.allow(entry.limiter, os.clock()) then
			Session.choose(entry.session, turn, index)
		end
	end)
	remote.Parent = script.Parent

	RunService.Heartbeat:Connect(function()
		stepAll(self)
	end)
	Players.PlayerAdded:Connect(function(player)
		join(self, player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		leave(self, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(join, self, player)
	end
	game:BindToClose(function()
		for player in table.clone(self._entries) do
			task.spawn(leave, self, player)
		end
		while self._leaving > 0 do
			task.wait()
		end
	end)
	return self
end

-- The player's story, nil until it is loaded. Read and set its variables with
-- `story.variablesState` while no turn is running, for example in `onTurn`.
function methods.GetStory(self: Server, player: Player): any
	local entry = self._entries[player]
	return if entry and entry.session then entry.session.story else nil
end

-- Starts a conversation at a knot or stitch, with arguments for its parameters.
-- Without a path, the story goes on where it was. Returns false if the story is
-- not loaded, is working on a turn, or has nothing left to show.
function methods.Start(self: Server, player: Player, path: string?, ...: any): boolean
	local entry = self._entries[player]
	if not entry or not entry.session or not Session.start(entry.session, path, ...) then
		return false
	end
	entry.talking = true
	return true
end

-- Ends the conversation and closes it for the player.
function methods.Stop(self: Server, player: Player)
	local entry = self._entries[player]
	if not entry or not entry.session or not entry.talking then
		return
	end
	self._remote:FireClient(player, nil)
	if Session.stop(entry.session) then
		notifyEnd(self, entry)
	end
end

-- Whether the player is in a conversation.
function methods.IsTalking(self: Server, player: Player): boolean
	local entry = self._entries[player]
	return entry ~= nil and entry.talking
end

-- Saves now, in addition to the regular saves every minute and when the player
-- leaves.
function methods.Save(self: Server, player: Player)
	local entry = self._entries[player]
	if entry then
		task.spawn(persist, self, entry, false)
	end
end

return Server
