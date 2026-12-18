--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Exercise the debugger's actual gates and event handlers without a network or a save store.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local Policy = require("../../modules/debugger/src/Policy")
local ink = require("../../modules/ink/src")
local Language = require("../../plugin/core/Language")
local source = fs.readFile("modules/debugger/src/InkDebugger.luau")

local function newSignal()
	local signal = {}
	function signal:Connect(callback)
		self.fire = callback
		return {
			Disconnect = function()
				self.fire = nil
			end,
		}
	end
	signal.Once = signal.Connect
	return signal
end

local function scenario(studio, mode, store, override)
	local configured = mode
	local now = 0
	local objects = {}
	local function create(class)
		local node = {
			ClassName = class,
			Destroying = newSignal(),
			change = newSignal(),
			OnServerEvent = newSignal(),
		}
		function node:GetPropertyChangedSignal()
			return self.change
		end
		function node:Destroy()
			for _, child in objects do
				if child.Parent == self then
					child:Destroy()
				end
			end
			self.Parent = nil
			if self.Destroying.fire then
				self.Destroying.fire()
			end
		end
		function node:SetAttribute(key, value)
			self[key] = value
		end
		function node:FindFirstChild(name)
			for _, child in objects do
				if child.Parent == self and child.Name == name then
					return child
				end
			end
		end
		function node:FireClient(target, serial, turn, choices, values, _, canEdit, rejected, id)
			self.id = id
			self.to = target
			self.last = serial
			self.turn = turn
			self.choices = choices
			self.values = table.clone(values)
			self.write = canEdit
			self.rejected = rejected
		end
		table.insert(objects, node)
		return node
	end
	local handler = create("ModuleScript")
	function handler:IsDescendantOf(service)
		return service ~= nil
	end
	function handler:GetAttribute()
		return configured
	end
	function handler:GetAttributeChangedSignal()
		return newSignal()
	end
	local script = handler
	script.Policy = Policy
	script.Panel = {
		Clone = function()
			return create("LocalScript")
		end,
	}
	local players = { PlayerRemoving = newSignal() }
	local function player(name)
		local p = {
			Parent = players,
			Name = name,
			ready = true,
			gui = create("PlayerGui"),
			story = ink.Compiler.new(Language.text("helloStory")):Compile(),
		}
		function p:WaitForChild()
			return self.gui
		end
		return p
	end
	local a, b = player("A"), player("B")
	function players:GetPlayers()
		return { a, b }
	end
	local run = {
		IsStudio = function()
			return studio
		end,
		IsRunning = function()
			return true
		end,
		IsServer = function()
			return true
		end,
	}
	local services = { ServerScriptService = {}, RunService = run, Players = players }
	function services:GetService(key)
		return self[key]
	end
	local observer = nil
	local server = {
		UsesStore = function()
			return store ~= nil
		end,
		ObserveStory = function(_, cb)
			assert(not observer, "Duplicate attachment")
			observer = cb
			return function()
				observer = nil
			end
		end,
		IsReady = function(_, p)
			return p.ready
		end,
		IsTalking = function()
			return false
		end,
		CanEditVariables = function(_, p)
			return not p.busy
		end,
		GetStory = function(_, p)
			return p.story
		end,
	}
	local factory = luau.load(source, {
		environment = {
			game = services,
			script = script,
			Instance = { new = create },
			Enum = { ZIndexBehavior = { Sibling = 1 } },
			task = {
				spawn = function(fn)
					fn()
				end,
			},
			os = {
				clock = function()
					return now
				end,
			},
			require = function(m)
				return m
			end,
		},
	})()
	assert(not factory.attach({}), "Unsupported server")
	assert(not factory.attach(server, "Fake"), "Unexpected panel mode")
	local secondary = table.clone(server)
	local observeSecond = nil
	local extra = {
		[a] = ink.Compiler.new(Language.text("helloStory")):Compile(),
		[b] = ink.Compiler.new(Language.text("helloStory")):Compile(),
	}
	secondary.GetStory = function(_, p)
		return extra[p]
	end
	secondary.ObserveStory = function(_, cb)
		observeSecond = cb
		return function()
			observeSecond = nil
		end
	end
	local group = { Quest = server, Shop = secondary }
	assert(
		not factory.attachGroup({}) and not factory.attachGroup({ Quest = server, Shop = server }),
		"Invalid group accepted"
	)
	local mixed = table.clone(secondary)
	mixed.UsesStore = function()
		return true
	end
	assert(
		not factory.attachGroup({ Quest = server, Shop = mixed }),
		"Stored member was not rejected"
	)
	if not studio or store then
		assert(not factory.attachGroup(group, override), "Unsafe group attachment")
	elseif mode == "Edit" and not override then
		assert(
			factory.attachGroup(group) and factory.attachGroup(group) and not factory.attach(server),
			"Group attachment"
		)
		local root = handler:FindFirstChild("Debug")
		local primary = root:FindFirstChild("Quest"):FindFirstChild("A"):FindFirstChild("reply")
		local shop = root:FindFirstChild("Shop"):FindFirstChild("A"):FindFirstChild("reply")
		local panel = a.gui:FindFirstChild("InkDebug")
		local channel = panel:FindFirstChild("Variables")
		channel.OnServerEvent.fire(a)
		local initial = shop.Value
		local stale = channel.last
		assert(
			primary ~= shop and primary.Value == initial and channel.id == "Quest",
			"Shared debug row"
		)
		observeSecond(a, 2)
		assert(channel.id == "Shop" and channel.last ~= stale, "Wrong focused story")
		now += 1
		channel.OnServerEvent.fire(a, stale, "reply", "late")
		assert(channel.rejected and shop.Value == initial, "Edit crossed stories")
		now += 1
		channel.OnServerEvent.fire(a, channel.last, "reply", "Hi Shop")
		assert(
			shop.Value == "Hi Shop"
				and primary.Value == initial
				and extra[b].variablesState.reply == initial,
			"Edit escaped Shop"
		)
		primary.Value = "Hi Quest"
		primary.change.fire()
		assert(
			a.story.variablesState.reply == "Hi Quest" and channel.id == "Shop",
			"Explorer changed focus"
		)
		observer(a, 3)
		assert(channel.id == "Quest" and channel.values.reply == "Hi Quest", "Quest did not resume")
		players.PlayerRemoving.fire(a)
		assert(
			not panel.Parent and not root:FindFirstChild("Shop"):FindFirstChild("A"),
			"Leaked player"
		)
		factory.detach()
		assert(not observeSecond and not observer and not root.Parent, "Leaked group")
		a.story:ResetState()
	end
	local ok = factory.attach(server, override)
	mode = override or mode
	if not studio or store then
		assert(
			not ok and #objects == 3 and not observer,
			"Debug objects in live or persistent session"
		)
		return
	end
	assert(ok and factory.attach(server) and observer, "Missing or duplicate observer")
	assert(not factory.attach(table.clone(server)), "Attached to another server")
	assert(
		not factory.attach(server, if mode == "Edit" then "View" else "Edit"),
		"Changed mode mid-session"
	)
	local inspect = observer
	local debugFolder = assert(handler:FindFirstChild("Debug"), "Missing debug object")
	local native =
		assert(debugFolder:FindFirstChild("A"):FindFirstChild("reply"), "Missing debug object")
	local initial = a.story.variablesState.reply
	assert(native.Value == initial, "Initial reply")
	a.story.variablesState.reply = "External change"
	factory.refresh(a)
	assert(native.Value == "External change", "Manual refresh did not update Explorer")
	a.story.variablesState.reply = initial
	factory.refresh(a)
	local gui = a.gui:FindFirstChild("InkDebug")
	if mode ~= "Edit" and mode ~= "View" then
		assert(not gui and not b.gui:FindFirstChild("InkDebug"), "Unexpected panel")
		native.Value = "Test"
		native.change.fire()
		assert(a.story.variablesState.reply == "Test", "Server edit failed")
		return
	end
	local channel = assert(gui:FindFirstChild("Variables"), "Missing debug object")
	local function request(...)
		now += 1
		channel.OnServerEvent.fire(...)
	end
	request(a)
	assert(
		channel.to == a and channel.values.reply == initial and channel.write == (mode == "Edit"),
		"Wrong player or mode"
	)
	local version = channel.last
	request(b, version, "reply", "Other")
	assert(
		channel.to == a and a.story.variablesState.reply == initial,
		"Wrong sender changed the story"
	)
	if mode == "View" then
		request(a, version, "reply", "Changed")
		assert(channel.rejected and a.story.variablesState.reply == initial, "View allowed an edit")
		return
	end
	a.story:ContinueMaximally()
	inspect(a, 1)
	assert(channel.turn == 1 and channel.choices == 2, "Turn missing")
	request(a, version, "reply", "Late")
	assert(channel.rejected and native.Value == initial, "Old revision applied")
	local current = channel.last
	for _, bad in { false, 1, {}, string.rep("x", 1025), "\255", "\0", "two\nlines" } do
		request(a, current, "reply", bad)
		assert(channel.rejected and native.Value == initial, "Invalid value applied")
	end
	request(a, current, "missing", "New")
	assert(channel.rejected and a.story.variablesState.missing == nil, "Undeclared variable added")
	a.busy = true
	request(a, current, "reply", "Busy")
	native.Value = "Busy"
	native.change.fire()
	assert(native.Value == initial and channel.rejected, "Busy story edited")
	a.busy = false
	request(a, current, "reply", "Changed 貓")
	assert(native.Value == "Changed 貓" and not channel.rejected, "Unicode edit rejected")
	assert(b.story.variablesState.reply == initial, "Cross-player write")
	channel.OnServerEvent.fire(a, channel.last, "reply", "Burst")
	assert(native.Value == "Changed 貓", "Rate limit failed")
	a.story:ChooseChoiceIndex(1)
	assert(a.story:ContinueMaximally() == "Changed 貓\n", "Edit did not affect the next line")
	a.story:ResetState()
	inspect(a, 2)
	assert(native.Value == initial, "Reset did not refresh")
	players.PlayerRemoving.fire(a)
	request(a, channel.last, "reply", "Gone")
	assert(
		not debugFolder:FindFirstChild("A")
			and not gui.Parent
			and a.story.variablesState.reply == initial,
		"Disconnect left an inspector active"
	)
	assert(debugFolder:FindFirstChild("B"), "Another player lost their folder")
	factory.detach()
	factory.detach()
	assert(not observer and not debugFolder.Parent, "Observer leak")
	assert(factory.attach(server), "Cannot reattach")
	factory.detach()
end
for _, mode in { "Off", "View", "Edit", "Unknown" } do
	scenario(false, mode, nil)
	scenario(true, mode, {})
	scenario(true, mode, nil)
end
scenario(true, "Off", nil, "Edit")
scenario(true, "Edit", nil, "View")
scenario(false, "Off", nil, "Edit")
scenario(true, "Off", {}, "Edit")
assert(
	Policy.valid("", "市場・貓 👩🏽‍🚀") and not Policy.valid("", "hi\127"),
	"Unicode panel input"
)
assert(not Policy.panel(true, false, nil, "Edit"), "Client enabled the panel")
assert(Policy.valid(false, true) and Policy.valid(2.5, -5), "Valid values rejected")
for _, bad in { 0 / 0, math.huge, -math.huge, 1e50, "42", true, {} } do
	assert(not Policy.valid(1, bad), "Invalid number accepted")
end
assert(not Policy.valid({}, {}), "Table was writable")
print(
	"Passed debug checks for Studio, production, stores, permissions, validation, turn changes and player isolation."
)
