--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StudioTestService = game:GetService("StudioTestService")

local InkRoblox = ReplicatedStorage:WaitForChild("InkRoblox")
local Server = require(InkRoblox.Server)
local ink = require(InkRoblox.ink) :: any

local PLAYERS = 2
local SOURCE = [[
EXTERNAL who()
EXTERNAL pay(amount)
VAR paid = 0
=== talk ===
Hello {who()}. # speaker: Tester # loc: test.hello # arg name: {who()}
Second line.
+ [Pay # loc: test.pay]
	~ pay(1)
	~ paid += 1
	Paid {paid}.
	-> talk
+ [Loop] -> loop
+ [Leave]
	Bye {who()}.
- -> END
=== loop ===
{paid > -1: -> loop}
-> END
]]

local failures: { string } = {}
local passed = 0
local function check(name: string, ok: boolean)
	if ok then
		passed += 1
	else
		table.insert(failures, name)
	end
end

local function waitFor(name: string, condition: () -> any)
	local deadline = os.clock() + 20
	while not condition() and os.clock() < deadline do
		task.wait()
	end
	check(name, condition() and true or false)
end

local values: { [string]: any } = {}
local paid: { [Player]: number } = {}
local ready: { [Player]: boolean } = {}
local ended: { [Player]: number } = {}
local turns: { [Player]: { Server.Turn } } = {}
local errors: { string } = {}

local report = Instance.new("RemoteFunction")
report.Name = "InkTest"
report.Parent = ReplicatedStorage

local server = Server.new({
	story = ink.Compiler.new(SOURCE):Compile():ToJson(),
	store = {
		UpdateAsync = function(_, key: string, change: (any) -> ...any)
			task.wait(0.2)
			local value = change(values[key])
			if value ~= nil then
				values[key] = value
			end
		end,
	},
	setup = function(player, story)
		story:BindExternalFunction("who", function()
			return player.Name
		end, true)
		story:BindExternalFunction("pay", function(amount)
			paid[player] = (paid[player] or 0) + amount
		end)
	end,
	onReady = function(player)
		ready[player] = true
	end,
	onTurn = function(player, turn)
		turns[player] = turns[player] or {}
		table.insert(turns[player], turn)
	end,
	onEnd = function(player)
		ended[player] = (ended[player] or 0) + 1
	end,
	onError = function(message, player)
		table.insert(errors, `{player.Name}: {message}`)
	end,
})

local function ask(player: Player, what: string): any
	local ok, result = pcall(function()
		return report:InvokeClient(player, what)
	end)
	if not ok then
		return { passed = 0, failures = { `{what}: {result}` } }
	end
	return result
end

local function include(player: Player, what: string)
	local result = ask(player, what)
	passed += result.passed
	for _, failure in result.failures do
		table.insert(failures, `{player.Name} {failure}`)
	end
end

local function run()
	waitFor("two players with a story", function()
		local list = Players:GetPlayers()
		return #list == PLAYERS and ready[list[1]] and ready[list[2]]
	end)
	local list = Players:GetPlayers()
	local first, second = list[1], list[2]
	check("start", server:Start(first, "talk") and server:Start(second, "talk"))
	waitFor("both get a turn", function()
		return turns[first] and turns[second]
	end)

	-- The first client sends invalid requests. Nothing may happen.
	include(first, "attack")
	task.wait(1)
	check("invalid requests do not start turns", #turns[first] == 1 and #turns[second] == 1)
	check("invalid requests do not pay", (paid[first] or 0) == 0 and (paid[second] or 0) == 0)
	task.wait(2)

	-- The same choice three times is one choice.
	include(first, "pay")
	waitFor("the choice starts a turn", function()
		return #turns[first] == 2
	end)
	task.wait(0.5)
	check("a repeated choice counts once", paid[first] == 1 and #turns[first] == 2)
	check("the other story is unchanged", server:GetStory(second).variablesState.paid == 0)
	include(second, "only own text")

	include(second, "view")
	waitFor("the dialogue box sends the choice", function()
		return paid[second] == 1
	end)

	-- An endless turn of one player
	include(first, "loop")
	local frames = 0
	local start = os.clock()
	while #errors == 0 and os.clock() - start < 20 do
		task.wait()
		frames += 1
	end
	local rate = frames / (os.clock() - start)
	check(`the endless turn fails ({errors[1]})`, string.find(errors[1] or "", "seconds") ~= nil)
	check(`the server keeps its frame rate ({math.floor(rate)} per second)`, rate > 30)
	check("the conversation ends", not server:IsTalking(first) and ended[first] == 1)
	include(first, "closed")
	check("the story can go on", server:Start(first))
	waitFor("the turn before the failure is shown again", function()
		local turn = turns[first][#turns[first]]
		return #turns[first] == 3 and turn.lines[1].text == "Paid 1."
	end)

	server:Stop(second)
	check("stop", not server:IsTalking(second) and ended[second] == 1)

	-- Leaving stores the story and gives up the lock.
	local key = tostring(first.UserId)
	server:Save(first)
	waitFor("saves with a lock", function()
		return values[key].data and values[key].lock
	end)
	first:Kick("end of the test")
	waitFor("leaving releases the save", function()
		return values[key].lock == nil
	end)
	check("the save has the state", string.find(values[key].data.state, '"paid":1', 1, true) ~= nil)
	check("the story is gone", server:GetStory(first) == nil)
	check("no other errors", #errors == 1)
end

local ok, problem = pcall(run)
if not ok then
	table.insert(failures, `error: {problem}`)
end
StudioTestService:EndTest(`{passed} passed, {#failures} failed\n{table.concat(failures, "\n")}`)
