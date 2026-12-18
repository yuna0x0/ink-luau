--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Package entry point. The Studio model exposes the same modules as children.
local Server = require(script.Server)
local Client = require(script.Client)
local DialogueView = require(script.DialogueView)
local Stories = require(script.Stories)

export type Server = Server.Server
export type ServerOptions = Server.Options
export type GroupOptions = Server.GroupOptions
export type GroupStory = Server.GroupStory
export type Group = Server.Group
export type Store = Server.Store
export type Turn = Server.Turn
export type Line = Server.Line
export type Choice = Server.Choice
export type Client = Client.Client
export type ClientOptions = Client.Options
export type DialogueView = DialogueView.DialogueView
export type ViewOptions = DialogueView.Options
export type ProjectInfo = Stories.ProjectInfo

return table.freeze({
	-- Create a per-player story server.
	Server = Server,
	-- Connect a player to the game server.
	Client = Client,
	-- Display lines and choices in a PlayerGui.
	DialogueView = DialogueView,
	-- Bind prompts to story knots.
	Interaction = require(script.Interaction),
	-- Read saved Studio projects on the server.
	Stories = Stories,
	-- Translate lines and choices.
	Localisation = require(script.Localisation),
	-- Use the same runtime as the server.
	ink = require(script.ink),
})
