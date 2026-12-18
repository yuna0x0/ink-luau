--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Each player has one panel. Explorer can inspect every story at once.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Policy = require(script.Policy)
local handler = script
local classes =
	{ boolean = "BoolValue", number = "NumberValue", string = "StringValue" } :: { [string]: string }

local InkDebugger = {}
type Server = {
	UsesStore: (Server) -> boolean,
	ObserveStory: (Server, (Player, number?) -> ()) -> () -> (),
	IsReady: (Server, Player) -> boolean,
	IsTalking: (Server, Player) -> boolean,
	CanEditVariables: (Server, Player) -> boolean,
	GetStory: (Server, Player) -> any,
}
local function supports(server: any): boolean
	return type(server) == "table"
		and type(server.UsesStore) == "function"
		and type(server.ObserveStory) == "function"
		and type(server.CanEditVariables) == "function"
		and type(server.IsReady) == "function"
		and type(server.IsTalking) == "function"
		and type(server.GetStory) == "function"
end
type Group = { [string]: Server }
type Display = {
	id: string?,
	revision: number,
	event: RemoteEvent?,
	gui: ScreenGui?,
	edit: ((string, any) -> boolean)?,
	send: ((boolean?) -> ())?,
}
local attached: (Server | Group)? = nil
local attachedMode: string? = nil
local stop: (() -> ())?
local sync: ((Player, number?) -> ())?

local function attach(
	source: Server | Group,
	grouped: boolean,
	panelMode: ("Off" | "View" | "Edit")?
): boolean
	if
		not RunService:IsStudio()
		or not RunService:IsServer()
		or not RunService:IsRunning()
		or not script:IsDescendantOf(game:GetService("ServerScriptService"))
		or type(source) ~= "table"
	then
		return false
	end
	local members: Group = if grouped
		then table.clone(source :: Group)
		else { [""] = source :: Server }
	local ids: { string } = {}
	local seen: { [Server]: boolean } = {}
	for id, server in members do
		if
			type(id) ~= "string"
			or (grouped and (#id == 0 or #id > 100 or not utf8.len(id) or id:find("[%z\1-\31\127]")))
			or not supports(server)
			or server:UsesStore()
			or seen[server]
		then
			return false
		end
		seen[server] = true
		table.insert(ids, id)
	end
	if #ids == 0 then
		return false
	end
	table.sort(ids, function(a: string, b: string)
		return b ~= "Main" and (a == "Main" or a < b)
	end)
	if panelMode ~= nil and panelMode ~= "Off" and panelMode ~= "View" and panelMode ~= "Edit" then
		return false
	end
	if attached then
		return source == attached and (panelMode == nil or panelMode == attachedMode)
	end
	if handler:FindFirstChild("Debug") then
		return false
	end
	local running = true
	local configured = handler:GetAttribute("InkDebug")
	local mode = panelMode
		or (if configured == "View" or configured == "Edit" then configured else "Off")
	local root = Instance.new("Folder")
	root.Name, root.Parent = "Debug", handler
	local displays: { [Player]: Display } = {}
	local function close(player: Player)
		local display = displays[player]
		displays[player] = nil
		if display then
			display.event = nil
			if display.gui then
				display.gui:Destroy()
			end
		end
	end
	local function open(player: Player, display: Display)
		if not Policy.panel(RunService:IsStudio(), RunService:IsServer(), nil, mode) then
			return
		end
		local parent = player:WaitForChild("PlayerGui", 10)
		if
			not parent
			or displays[player] ~= display
			or not running
			or player.Parent ~= Players
			or handler:GetAttribute("InkDebug") ~= configured
		then
			return
		end
		local gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "InkDebug", false, 100
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.AutoLocalize = false
		local channel = Instance.new("RemoteEvent")
		channel.Name, channel.Parent = "Variables", gui
		local last = -math.huge
		channel.OnServerEvent:Connect(
			function(sender: Player, serial: unknown, name: unknown, value: unknown)
				if
					sender ~= player
					or display.event ~= channel
					or not running
					or displays[player] ~= display
				then
					return
				end
				if handler:GetAttribute("InkDebug") ~= configured then
					close(player)
					return
				end
				local now = os.clock()
				local send = display.send
				if now - last < 0.1 or not send then
					return
				end
				last = now
				if serial == nil then
					send(nil)
					return
				end
				local edit = display.edit
				if
					mode ~= "Edit"
					or serial ~= display.revision
					or type(name) ~= "string"
					or #name > 1024
					or not edit
					or not edit(name, value)
				then
					send(true)
				end
			end
		)
		display.gui, display.event = gui, channel
		local client = script.Panel:Clone()
		client.Enabled = true
		client.Parent = gui
		gui.Parent = parent
	end
	local function watch(
		player: Player,
		id: string,
		folder: Folder,
		display: Display
	): (number?) -> ()
		local server = members[id]
		local nodes: { [string]: any } = {}
		local values: { [string]: any } = {}
		local editable: { [string]: boolean } = {}
		local turn, choices = 0, 0
		local function active(): boolean
			return running
				and displays[player] == display
				and folder.Parent ~= nil
				and player.Parent == Players
				and server:IsReady(player)
				and not server:UsesStore()
				and handler:GetAttribute("InkDebug") == configured
		end
		local function send(rejected: boolean?)
			local event = display.event
			if event and active() and display.id == id then
				event:FireClient(
					player,
					display.revision,
					turn,
					choices,
					values,
					editable,
					mode == "Edit",
					rejected == true,
					if grouped then id else nil
				)
			end
		end
		local refresh: (number?) -> ()
		local function edit(name: string, value: any): boolean
			if
				not active()
				or not editable[name]
				or not Policy.apply(server, player, name, values[name], value)
			then
				return false
			end
			refresh(nil)
			return true
		end
		local function field(name: string, class: string)
			local node: any = Instance.new(class)
			node.Name = name
			nodes[name] = node
			node:GetPropertyChangedSignal("Value"):Connect(function()
				if
					nodes[name] == node
					and node.Value ~= values[name]
					and not edit(name, node.Value)
				then
					node.Value = values[name]
				end
			end)
			node.Parent = folder
			return node
		end
		local pending = false
		function refresh(nextTurn: number?)
			if not active() then
				return
			end
			turn = nextTurn or turn
			if not server:CanEditVariables(player) then
				-- A range exit can finish the current line after onEnd.
				if not pending then
					pending = true
					task.delay(0.1, function()
						pending = false
						refresh(nil)
					end)
				end
				return
			end
			local story = server:GetStory(player)
			choices = #story.currentChoices
			folder:SetAttribute("Turn", turn)
			folder:SetAttribute("Choices", choices)
			folder:SetAttribute("Talking", server:IsTalking(player))
			for name, value in story.variablesState do
				local class = classes[type(value)] or "StringValue"
				local node = nodes[name]
				if node and node.ClassName ~= class then
					node:Destroy()
					node = nil
				end
				node = node or field(name, class)
				editable[name] = Policy.valid(value, value)
				values[name] = if classes[type(value)] then value else tostring(value)
				node:SetAttribute("ReadOnly", not editable[name])
				node.Value = values[name]
			end
			if display.id == nil or nextTurn or server:IsTalking(player) then
				display.id = id
			end
			if display.id == id then
				display.revision += 1
				display.send = send
				display.edit = function(name, value)
					for otherId, other in members do
						if otherId ~= id and other:IsTalking(player) then
							return false
						end
					end
					return display.id == id and edit(name, value)
				end
				send(nil)
			end
		end
		return refresh
	end

	local watches: { [Player]: { [string]: (number?) -> () } } = {}
	local roots: { [string]: Folder } = {}
	local disconnects: { () -> () } = {}
	local function inspect(player: Player, id: string, turn: number?)
		if not running or not members[id]:IsReady(player) or player.Parent ~= Players then
			return
		end
		local display = displays[player]
		if not display then
			display = { revision = 0 } :: Display
			displays[player] = display
			watches[player] = {}
			-- Initial attachment is deterministic even if ready events arrive out of order.
			for _, key in ids do
				if members[key]:IsReady(player) then
					local folder = Instance.new("Folder")
					folder.Name, folder.Parent = player.Name, roots[key]
					local refresh = watch(player, key, folder, display)
					watches[player][key] = refresh
					refresh(if key == id then turn else nil)
				end
			end
			local current = display
			task.spawn(function()
				open(player, current)
			end)
		else
			local refresh = watches[player][id]
			if refresh then
				refresh(turn)
			end
		end
	end
	attached, attachedMode = source, mode
	sync = function(player)
		for _, id in ids do
			inspect(player, id, nil)
		end
	end
	for _, id in ids do
		local parent = root
		if grouped then
			parent = Instance.new("Folder")
			parent.Name, parent.Parent = id, root
		end
		roots[id] = parent
	end
	for _, id in ids do
		table.insert(
			disconnects,
			members[id]:ObserveStory(function(player, turn)
				inspect(player, id, turn)
			end)
		)
	end
	local leaving = Players.PlayerRemoving:Connect(function(player)
		close(player)
		watches[player] = nil
		for _, parent in roots do
			local folder = parent:FindFirstChild(player.Name)
			if folder then
				folder:Destroy()
			end
		end
	end)
	local changed = handler:GetAttributeChangedSignal("InkDebug"):Connect(InkDebugger.detach)
	local destroyed = handler.Destroying:Connect(InkDebugger.detach)
	stop = function()
		running = false
		for _, disconnect in disconnects do
			disconnect()
		end
		leaving:Disconnect()
		changed:Disconnect()
		destroyed:Disconnect()
		for player in displays do
			close(player)
		end
		root:Destroy()
		table.clear(watches)
	end
	for _, player in Players:GetPlayers() do
		inspect(player, ids[1], nil)
	end
	return true
end

-- Attach once to a running InkRoblox server in Studio. Returns false outside
-- Studio, for stored stories, or if this module already watches another server.
-- Pass Off, View or Edit for this session, or omit the mode to use InkDebug.
function InkDebugger.attach(server: Server, panelMode: ("Off" | "View" | "Edit")?): boolean
	return attach(server, false, panelMode)
end

-- Inspect a Server.group in Studio. Explorer separates stories by ID. Each
-- player's panel follows the last story shown. A store disables the whole group.
function InkDebugger.attachGroup(group: Group, panelMode: ("Off" | "View" | "Edit")?): boolean
	return attach(group, true, panelMode)
end

-- Refresh one player's inspector after a script changes variables between turns.
-- Ready, turn and end events refresh it automatically.
function InkDebugger.refresh(player: Player)
	if sync then
		sync(player, nil)
	end
end

-- Stop watching the server and remove the debug folders, panels and remotes.
function InkDebugger.detach()
	local cleanup = stop
	stop, sync, attached, attachedMode = nil, nil, nil, nil
	if cleanup then
		cleanup()
	end
end

return InkDebugger
