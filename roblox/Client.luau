--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Receives the player's turns from the server and sends their choices.

local Session = require(script.Parent.core.Session)

export type Turn = Session.Turn
export type Line = Session.Line
export type Choice = Session.Choice

export type Options = {
	-- The lines of a turn and the choices after them. The conversation ends
	-- with a turn without choices.
	onTurn: (turn: Turn) -> (),
	-- The server ended the conversation.
	onStop: () -> (),
}

type ClientData = { _remote: RemoteEvent, _turn: number?, _connection: RBXScriptConnection }

local Client = {}
local methods = {}
methods.__index = methods

export type Client = typeof(setmetatable({} :: ClientData, methods))

-- Waits until the server has started.
function Client.new(options: Options): Client
	local remote = script.Parent:WaitForChild("Conversation") :: RemoteEvent
	local self: Client
	self = setmetatable(
		{
			_remote = remote,
			_connection = remote.OnClientEvent:Connect(function(turn: Turn?)
				if turn then
					self._turn = turn.id
					options.onTurn(turn)
				else
					self._turn = nil
					options.onStop()
				end
			end),
		} :: ClientData,
		methods
	)
	return self
end

-- Sends the `index` of a choice of the current turn. Further calls have no
-- effect until the next turn arrives.
function methods.Choose(self: Client, index: number)
	if self._turn then
		self._remote:FireServer(self._turn, index)
		self._turn = nil
	end
end

-- Stops listening to the server.
function methods.Disconnect(self: Client)
	self._connection:Disconnect()
end

return Client
