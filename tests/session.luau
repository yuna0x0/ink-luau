--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The parts of the Roblox layer that do not need Roblox.

local Layout = require("../modules/roblox/src/core/Layout")
local Limiter = require("../modules/roblox/src/core/Limiter")
local Saves = require("../modules/roblox/src/core/Saves")
local Session = require("../modules/roblox/src/core/Session")
local SimpleJson: any = nil
local Strings = require("../modules/roblox/src/core/Strings")
local Tags = require("../modules/roblox/src/core/Tags")
local harness = require("./harness")

local STORY = [[
VAR coins = 5
VAR name = "Ada"
EXTERNAL pay(amount)
EXTERNAL fail()
Intro.
-> END

=== captain ===
Welcome aboard. # speaker: Captain
Coins: {coins}
* [Pay # loc: pay]
	~ pay(2)
	~ coins -= 2
	Paid.
	** [Sit]
		You sit.
	** [Stand]
		You stand.
* [Leave]
	Bye.
- -> END

=== greet(who) ===
Hello {who}.
-> END

=== endless ===
~ coins = 0
-> loop
= loop
{coins > -1: -> loop}
-> END

=== chatter ===
Again.
-> chatter

=== broken ===
~ coins = 100
Before.
~ fail()
After.
* [Never] -> END
]]

-- JSON as plain tables, like `HttpService:JSONDecode` returns it
local function plain(token: any): any
	if SimpleJson.isObject(token) then
		local object = {}
		for key, value in token.values do
			object[key] = plain(value)
		end
		return object
	elseif SimpleJson.isArray(token) then
		local array = {}
		for i, value in token do
			array[i] = plain(value)
		end
		return array
	elseif type(token) == "table" then
		return token.float
	end
	return token
end

return function(modules: any, t: harness.Harness)
	local ink = modules.ink
	SimpleJson = modules.SimpleJson
	local test, equal, same, throws = t.test, t.equal, t.same, t.throws

	local json = ink.Compiler.new(STORY):Compile():ToJson()

	local function new(onPay: ((any) -> ())?, warnings: { string }?): Session.Session
		return Session.new(function()
			local story = ink.Story.new(json)
			story:BindExternalFunction("pay", function(amount)
				if onPay then
					onPay(amount)
				end
			end)
			story:BindExternalFunction("fail", function()
				error("the shop is closed", 0)
			end)
			return story
		end, function(message)
			if warnings then
				table.insert(warnings, message)
			end
		end)
	end

	local function play(session: Session.Session): (Session.Event?, string?)
		for _ = 1, 10000 do
			local event, problem = Session.step(session, 5)
			if event then
				return event, problem
			end
		end
		return nil, nil
	end

	local function texts(items: { any }): { string }
		local result = {}
		for _, item in items do
			table.insert(result, item.text)
		end
		return result
	end

	local function turn(session: Session.Session): Session.Turn
		return assert(session.turn, "expected a turn")
	end

	-- Session ----------------------------------------------------------------

	test("session: plays a turn with lines, tags and choices", function()
		local session = new()
		equal(Session.start(session, "captain"), true)
		equal(session.status, "running")
		equal(play(session), "turn")
		equal(session.status, "waiting")
		same(texts(turn(session).lines), { "Welcome aboard.", "Coins: 5" })
		same(turn(session).lines[1].tags, { "speaker: Captain" })
		same(texts(turn(session).choices), { "Pay", "Leave" })
		same(turn(session).choices[1].tags, { "loc: pay" })
	end)

	test("session: a choice starts the next turn", function()
		local paid = 0
		local session = new(function(amount)
			paid += amount
		end)
		Session.start(session, "captain")
		play(session)
		equal(Session.choose(session, turn(session).id, 1), true)
		play(session)
		equal(paid, 2)
		same(texts(turn(session).lines), { "Paid." })
		same(texts(turn(session).choices), { "Sit", "Stand" })
		Session.choose(session, turn(session).id, 2)
		play(session)
		same(texts(turn(session).lines), { "You stand." })
		equal(#turn(session).choices, 0)
		equal(session.status, "idle")
	end)

	test("session: rejects everything that is not a current choice", function()
		local session = new()
		equal(Session.choose(session, 1, 1), false)
		Session.start(session, "captain")
		equal(Session.choose(session, 1, 1), false)
		play(session)
		local id = turn(session).id
		for _, index in { 0, 3, -1, 1.5, 0 / 0, math.huge, "1", {}, true } :: { any } do
			equal(Session.choose(session, id, index), false)
		end
		equal(Session.choose(session, id, nil), false)
		for _, other in { id - 1, id + 1, 0 / 0, tostring(id), {} } :: { any } do
			equal(Session.choose(session, other, 1), false)
		end
		equal(Session.choose(session, nil, 1), false)
		equal(session.status, "waiting")
		equal(session.story.variablesState.coins, 5)
	end)

	test("session: a repeated request does not answer the next turn", function()
		local session = new()
		Session.start(session, "captain")
		play(session)
		local id = turn(session).id
		equal(Session.choose(session, id, 1), true)
		equal(Session.choose(session, id, 1), false)
		play(session)
		equal(Session.choose(session, id, 1), false)
		same(texts(turn(session).choices), { "Sit", "Stand" })
	end)

	test("session: starts at the top, with arguments, and at an unknown knot", function()
		local session = new()
		equal(Session.start(session), true)
		play(session)
		same(texts(turn(session).lines), { "Intro." })
		equal(Session.start(session), false)
		Session.start(session, "greet", "Ada")
		play(session)
		same(texts(turn(session).lines), { "Hello Ada." })

		Session.start(session, "captain")
		play(session)
		throws("nowhere", function()
			Session.start(session, "nowhere")
		end)
		equal(session.status, "idle")
		equal(Session.start(session), true)
		play(session)
		same(texts(turn(session).choices), { "Pay", "Leave" })
	end)

	test("session: an endless turn is undone", function()
		local session = new()
		Session.start(session, "captain")
		play(session)
		Session.choose(session, turn(session).id, 1)
		play(session)
		equal(session.story.variablesState.coins, 3)
		local story = session.story
		Session.start(session, "endless")
		equal(Session.step(session, 1), nil)
		equal(Session.start(session, "captain"), false)
		local limit = Session.MAX_SECONDS
		Session.MAX_SECONDS = 0.05
		local event, problem = play(session)
		Session.MAX_SECONDS = limit
		equal(event, "failed")
		equal(string.match(problem or "", "seconds") ~= nil, true)
		equal(session.status, "idle")
		equal(session.story ~= story, true)
		equal(session.story.variablesState.coins, 3)
		Session.start(session)
		play(session)
		same(texts(turn(session).lines), { "Paid." })
		same(texts(turn(session).choices), { "Sit", "Stand" })
	end)

	test("session: limits the lines of a turn", function()
		local session = new()
		Session.start(session, "chatter")
		local event, problem = play(session)
		equal(event, "failed")
		equal(string.match(problem or "", "500 lines") ~= nil, true)
	end)

	test("session: an error of the game undoes the turn", function()
		local session = new()
		Session.start(session, "broken")
		local event, problem = play(session)
		equal(event, "failed")
		equal(string.match(problem or "", "the shop is closed") ~= nil, true)
		equal(session.story.variablesState.coins, 5)
		Session.start(session, "captain")
		equal(play(session), "turn")
	end)

	test("session: saves and goes on in a new session", function()
		local session = new()
		Session.start(session, "captain")
		play(session)
		Session.choose(session, turn(session).id, 1)
		-- Completes the running turn
		local saved = Session.save(session)
		local other = new()
		Session.load(other, saved)
		equal(Session.start(other), true)
		play(other)
		same(texts(turn(other).lines), { "Paid." })
		same(texts(turn(other).choices), { "Sit", "Stand" })
		equal(other.story.variablesState.coins, 3)
		for _, bad in { {}, { state = "{}", lines = {} }, { state = 1, lines = {} }, 5 } :: { any } do
			throws("", function()
				Session.load(other, bad)
			end)
		end
		equal(other.story.variablesState.coins, 3)
	end)

	test("session: stops while waiting and while running", function()
		local session = new()
		Session.start(session, "captain")
		play(session)
		equal(Session.stop(session), true)
		equal(Session.choose(session, turn(session).id, 1), false)

		local inside: any = nil
		session = new(function()
			-- The game ends the conversation from a call of the story.
			equal(Session.stop(session), false)
			equal(Session.start(session, "captain"), false)
			inside = Session.save(session)
		end)
		Session.start(session, "captain")
		play(session)
		Session.choose(session, turn(session).id, 1)
		equal(play(session), "stopped")
		equal(session.status, "idle")
		equal(string.find(inside.state, '"coins":3', 1, true), nil)
		equal(Session.start(session, "greet", "Ada"), true)
		equal(play(session), "turn")
	end)

	test("session: leaving before a purchase never runs the purchase", function()
		local charges = 0
		local session = new(function()
			charges += 1
		end)
		Session.start(session, "captain")
		play(session)
		local id = turn(session).id
		assert(Session.choose(session, id, 1))
		Session.stop(session)
		local saved = Session.checkpoint(session)
		equal(play(session), "stopped")
		equal(charges, 0)
		local restored = new()
		Session.load(restored, saved)
		assert(Session.start(restored))
		play(restored)
		same(texts(turn(restored).choices), { "Pay", "Leave" })
		equal(restored.story.variablesState.coins, 5)
	end)

	test("session: closing during a game action does not replay the action", function()
		local calls = 0
		local session = new(function()
			calls += 1
			coroutine.yield("waiting")
		end)
		Session.start(session, "captain")
		play(session)
		local id = turn(session).id
		assert(Session.choose(session, id, 1))
		local thread = coroutine.create(function()
			return play(session)
		end)
		local ok, event = coroutine.resume(thread)
		assert(ok and event == "waiting", "Expected a suspended payment")
		Session.stop(session)
		local before = Session.checkpoint(session)
		local finished, result = coroutine.resume(thread)
		assert(finished and result == "stopped", "Interrupted turn was delivered")
		local restored = new()
		Session.load(restored, before)
		equal(restored.story.variablesState.coins, 5)
		equal(session.story.variablesState.coins, 3)
		assert(Session.start(session))
		play(session)
		equal(calls, 1)
		equal(Session.choose(session, id, 1), false)
	end)

	-- Saves ------------------------------------------------------------------

	-- Two servers with one store and one clock
	local function world()
		local self = { time = 1000, values = {} :: any, failures = 0, calls = 0 }
		local store = {}
		function store.UpdateAsync(_: any, key: string, change: (any) -> ...any)
			self.calls += 1
			if self.failures > 0 then
				self.failures -= 1
				error("request failed", 0)
			end
			local value = change(self.values[key])
			if value ~= nil then
				self.values[key] = value
			end
		end
		local function server(name: string): Saves.Saves
			return Saves.new(store, {
				owner = name,
				now = function()
					return self.time
				end,
				wait = function(seconds)
					self.time += seconds
				end,
			})
		end
		return self, server
	end
	local function value(data: any): () -> any
		return function()
			return data
		end
	end

	test("saves: a departed player cannot claim a lock while waiting", function()
		local state, server = world()
		local a, b = server("a"), server("b")
		assert(Saves.load(a, "1", { 1 }))
		local before = state.time
		local ok = Saves.load(b, "1", { 1 }, function()
			return state.time == before
		end)
		equal(ok, false)
		equal(state.values["1"].lock.owner, "a")
		equal(Saves.owns(b, "1"), false)
		equal(state.time - before < Saves.LOCK_SECONDS, true)
	end)

	test("saves: stop before expiry and require a successful renewal", function()
		local state, server = world()
		local a = server("visit 1")
		local b = server("visit 2")
		assert(Saves.load(a, "1", { 1 }))
		equal(Saves.owns(a, "1"), true)
		state.time += Saves.LOCK_SECONDS - 1
		equal(Saves.owns(a, "1"), false)
		assert(Saves.save(a, "1", { 1 }, value("turn"), false))
		equal(Saves.owns(a, "1"), true)
		state.time += Saves.LOCK_SECONDS
		assert(Saves.load(b, "1", { 1 }))
		equal(Saves.save(a, "1", { 1 }, value("late"), true), false)
		equal(Saves.owns(a, "1"), false)
		equal(state.values["1"].data, "turn")
		assert(Saves.save(b, "1", { 1 }, value("next"), true))
		equal(Saves.owns(b, "1"), false)
	end)

	test("saves: stores, releases and loads on another server", function()
		local _, server = world()
		local a, b = server("a"), server("b")
		local ok, data = Saves.load(a, "1", { 1 })
		equal(ok, true)
		equal(data, nil)
		equal(Saves.save(a, "1", { 1 }, value("first"), true), true)
		ok, data = Saves.load(b, "1", { 1 })
		equal(ok, true)
		equal(data, "first")
	end)

	test("saves: waits for a lock that is in use, and fails", function()
		local state, server = world()
		local a, b = server("a"), server("b")
		Saves.load(a, "1", { 1 })
		Saves.save(a, "1", { 1 }, value("kept"), false)
		state.values["1"].lock.time = math.huge
		local before = state.values["1"]
		local ok, problem = Saves.load(b, "1", { 1 })
		equal(ok, false)
		equal(problem, "Another server still uses the save.")
		equal(state.values["1"], before)
	end)

	test("saves: takes over an expired lock, and the old server cannot write", function()
		local state, server = world()
		local a, b = server("a"), server("b")
		Saves.load(a, "1", { 1 })
		Saves.save(a, "1", { 1 }, value("old"), false)
		local start = state.time
		local ok, data = Saves.load(b, "1", { 1 })
		equal(ok, true)
		equal(data, "old")
		equal(state.time - start >= Saves.LOCK_SECONDS, true)
		Saves.save(b, "1", { 1 }, value("new"), false)
		local saved, problem = Saves.save(a, "1", { 1 }, value("stale"), true)
		equal(saved, false)
		equal(problem, "Another server took over the save.")
		equal(state.values["1"].data, "new")
	end)

	test("saves: tries again after failed requests", function()
		local state, server = world()
		local a = server("a")
		state.failures = 3
		equal(Saves.load(a, "1", { 1 }), true)
		state.failures = 99
		local ok, problem = Saves.save(a, "1", { 1 }, value("x"), false)
		equal(ok, false)
		equal(problem, "request failed")
		equal(a.busy["1"], nil)
	end)

	test("saves: does not touch a value it does not know", function()
		local state, server = world()
		state.values["1"] = { coins = 10 }
		local ok = Saves.load(server("a"), "1", { 1 })
		equal(ok, false)
		equal(state.values["1"].coins, 10)
		equal(Saves.save(server("a"), "1", { 1 }, value("x"), true), false)
		equal(state.values["1"].coins, 10)
	end)

	test("saves: a release that was stored before the request failed", function()
		local state, server = world()
		local a = server("a")
		Saves.load(a, "1", { 1 })
		local store: any = a.store
		local update = store.UpdateAsync
		local first = true
		store.UpdateAsync = function(self, key, change)
			update(self, key, change)
			if first then
				first = false
				error("timed out", 0)
			end
		end
		equal(Saves.save(a, "1", { 1 }, value("x"), true), true)
		equal(state.values["1"].data, "x")
		equal(state.values["1"].lock, nil)
	end)

	test("saves: a timed out release cannot overwrite a later session", function()
		local state, server = world()
		local a, b = server("a"), server("b")
		Saves.load(a, "1", { 1 })
		local store: any = a.store
		local update = store.UpdateAsync
		local first = true
		store.UpdateAsync = function(self, key, change)
			update(self, key, change)
			if first then
				first = false
				assert(Saves.load(b, key, { 1 }))
				assert(Saves.save(b, key, { 1 }, value("new"), true))
				error("timed out", 0)
			end
		end
		local saved = Saves.save(a, "1", { 1 }, value("old"), true)
		equal(state.values["1"].data, "new")
		equal(state.values["1"].lock, nil)
		equal(saved, false)
	end)

	test("saves: an error while preparing the data frees the key", function()
		local _, server = world()
		local a = server("a")
		Saves.load(a, "1", { 1 })
		throws("no data", function()
			Saves.save(a, "1", { 1 }, function()
				error("no data", 0)
			end, false)
		end)
		equal(a.busy["1"], nil)
	end)

	-- Other ------------------------------------------------------------------

	test("limiter: allows a burst, then a rate", function()
		local limiter = Limiter.new(2, 3, 0)
		local allowed = 0
		for _ = 1, 10 do
			allowed += if Limiter.allow(limiter, 0) then 1 else 0
		end
		equal(allowed, 3)
		equal(Limiter.allow(limiter, 0.4), false)
		equal(Limiter.allow(limiter, 0.6), true)
		equal(Limiter.allow(limiter, 0.6), false)
		Limiter.allow(limiter, 1000)
		equal(limiter.left, 2)
	end)

	test("layout: fits every screen", function()
		for _, screen in
			{
				{ 568, 262 }, -- small phone, landscape
				{ 320, 510 }, -- small phone, portrait
				{ 812, 317 },
				{ 390, 740 },
				{ 1024, 710 }, -- tablet
				{ 820, 1120 },
				{ 1366, 710 },
				{ 1920, 1022 },
				{ 3440, 1382 },
				{ 3840, 2102 },
				{ 240, 200 },
			} :: { { number } }
		do
			for _, text in { 35, 105, 5000 } do
				for _, choices in { 60, 200, 5000 } do
					for _, far in { true, false } do
						local name = `{screen[1]}x{screen[2]}, {text}, {choices}`
						local layout = Layout.compute(screen[1], screen[2], text, choices, far)
						local margin = 2 * layout.margin
						local width = (layout.width + margin) * layout.scale
						local height = layout.height + layout.gap + layout.choicesHeight + margin
						if
							width > screen[1] + 0.01
							or height * layout.scale > screen[2] + 0.01
							or layout.choicesWidth > layout.width
						then
							error(`{name}: larger than the screen`)
						elseif layout.button * layout.scale < 43.99 then
							error(`{name}: the buttons are too small`)
						elseif layout.choicesHeight < math.min(choices, layout.button) then
							error(`{name}: no room for a choice`)
						elseif layout.height < Layout.TEXT + 2 * Layout.PADDING_Y then
							error(`{name}: no room for text`)
						elseif screen[1] >= 320 and Layout.TEXT * layout.scale < 21.99 then
							error(`{name}: the text is too small`)
						end
					end
				end
			end
		end
		-- The minimum sizes of Xbox Accessibility Guideline 101
		local function pixels(height: number, far: boolean): number
			return Layout.TEXT * Layout.compute(height * 16 / 9, height, 35, 60, far).scale
		end
		equal(pixels(1080, false) >= 18 and pixels(2160, false) >= 36, true)
		equal(pixels(1080, true) >= 26 and pixels(2160, true) >= 52, true)
		-- The box keeps its height for one to three lines.
		local one = Layout.compute(1920, 1022, 35, 0, false)
		equal(one.height, Layout.compute(1920, 1022, 105, 0, false).height)
		equal(one.textScrolls, false)
		equal(Layout.compute(1920, 1022, 5000, 0, false).textScrolls, true)
		equal(Layout.compute(812, 317, 35, 5000, false).choicesScroll, true)
	end)

	test("tags: key and value", function()
		local function parse(tag: string): { string }
			return { Tags.parse(tag) }
		end
		same(parse("Speaker: The Captain "), { "speaker", "The Captain" })
		same(parse("time: 10:30"), { "time", "10:30" })
		same(parse(" dusk "), { "dusk", "" })
		equal(Tags.find({ "dusk", "anim: wave", "anim: bow" }, "anim"), "wave")
		equal(Tags.find({ "dusk" }, "anim"), nil)
	end)

	local function collect(source: string): ({ string }, { string })
		local root = SimpleJson.parseObject(ink.Compiler.new(source):Compile():ToJson()).values.root
		local entries, problems = Strings.collect(plain(root))
		local result = {}
		for _, entry in entries do
			table.insert(result, `{entry.key}={entry.source}`)
		end
		table.sort(result)
		return result, problems
	end

	test("strings: lines, choices and nested content", function()
		local result, problems = collect([[
VAR n = 2
VAR late = false
EXTERNAL has(item)
EXTERNAL take(item)
Not marked.
You have {n} tickets. # loc: tickets # arg n: {n}
{late:
	Late. # loc: late
- else:
	Early. # loc: early
}
* [Show # loc: show]
	Aboard. # loc: aboard
	** Stand[ up # loc: stand] by the rail. # loc: stood
	-- Off we go. # loc: go
* Wait # loc: wait
* {late} [Run {n} # loc: run # arg n: {n}]
* {has("Rope")} Climb[ up # loc: climb] the wall. # loc: climbed
	~ take("Rope")
	** {not has("Rope")} [Drop # loc: drop]
	-- Down.
- -> knot
== knot
In a knot. # loc: knot
-> END
]])
		same(problems, {})
		same(result, {
			"aboard=Aboard.",
			"climb=Climb up",
			"climbed=Climb the wall.",
			"drop=Drop",
			"early=Early.",
			"go=Off we go.",
			"knot=In a knot.",
			"late=Late.",
			"run=Run {n}",
			"show=Show",
			"stand=Stand up",
			"stood=Stand by the rail.",
			"tickets=You have {n} tickets.",
			"wait=Wait",
		})
	end)

	test("strings: reports what cannot be translated", function()
		local result, problems = collect([[
VAR n = 2
{n} left. # loc: argument
{n > 1: Many|One} left. # loc: start
Now {&one|two} left. # loc: middle
{n + 1} left. # loc: sum
One. # loc: twice
Two. # loc: twice
-> END
]])
		same(result, { "argument={n} left.", "twice=One." })
		equal(#problems, 5)
		for i, key in { "argument", "start", "middle", "sum", "twice" } do
			equal(string.match(problems[i], "^[^:]+"), key)
		end
	end)
end
