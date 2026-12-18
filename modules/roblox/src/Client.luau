--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Receives the player's turns from the server and sends their choices.

local Players = game:GetService("Players")
local Session = require(script.Parent.core.Session)

export type Turn = Session.Turn
export type Line = Session.Line
export type Choice = Session.Choice

export type Options = {
	-- The lines of a turn and the choices after them. The conversation ends
	-- with a turn without choices.
	onTurn: (turn: Turn) -> (),
	-- The conversation stopped or the character died or despawned.
	onStop: () -> (),
}

type ClientData = {
	_remote: RemoteEvent,
	_turn: number?,
	_count: number,
	_connections: { RBXScriptConnection },
	_death: RBXScriptConnection?,
}

local Client = {}
local methods = {}
methods.__index = methods

export type Client = typeof(setmetatable({} :: ClientData, methods))

-- Waits until the server has started.
function Client.new(options: Options): Client
	local remote = script.Parent:WaitForChild("Conversation") :: RemoteEvent
	local player = Players.LocalPlayer
	local self: Client =
		setmetatable({ _remote = remote, _connections = {}, _count = 0 } :: ClientData, methods)
	local shown: Model? = nil
	local visible = false
	local function stop()
		if self._death then
			self._death:Disconnect()
			self._death = nil
		end
		if visible then
			self._turn = nil
			shown = nil
			visible = false
			options.onStop()
		end
	end
	-- The final line can still be on screen after the server ends the turn.
	table.insert(
		self._connections,
		player.CharacterRemoving:Connect(function(character)
			if shown == character then
				stop()
			end
		end)
	)
	table.insert(
		self._connections,
		remote.OnClientEvent:Connect(function(turn: Turn?, owner: Model?)
			if not turn then
				stop()
				return
			end
			local character = player.Character
			if owner and owner ~= character then
				return
			end
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health <= 0 then
				stop()
				return
			end
			if shown ~= character then
				stop()
				shown = character
			end
			if humanoid and not self._death then
				self._death = humanoid.Died:Connect(stop)
			end
			visible = true
			self._count = #turn.choices
			self._turn = if self._count > 0 then turn.id else nil
			options.onTurn(turn)
		end)
	)
	return self
end

-- Whether a choice is available. Pass the turn ID captured when drawing a button
-- to ignore clicks from an older turn. The server still validates each choice.
function methods.CanChoose(self: Client, index: number, turnId: number?): boolean
	return self._turn ~= nil
		and (turnId == nil or turnId == self._turn)
		and type(index) == "number"
		and index >= 1
		and index <= self._count
		and index % 1 == 0
end

-- Sends a choice once. Invalid indices and stale turn IDs leave the current choices available.
function methods.Choose(self: Client, index: number, turnId: number?)
	if self:CanChoose(index, turnId) then
		local current = self._turn
		self._turn = nil
		self._remote:FireServer(current, index)
	end
end

-- Stops listening to the server.
function methods.Disconnect(self: Client)
	self._turn = nil
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	if self._death then
		self._death:Disconnect()
		self._death = nil
	end
end

return Client
