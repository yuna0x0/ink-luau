--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Tests of the API. Those with a counterpart in ink's tests/Tests.cs have the
-- same stories and expectations.

local harness = require("./harness")

return function(ink: any, t: harness.Harness)
	local stories = require("./data/stories") :: any
	local test, equal, same, throws = t.test, t.equal, t.same, t.throws

	local function load(name: string): any
		return ink.Story.new(stories[name])
	end

	test("format checks are public and reject malformed versions", function()
		local formats = ink.Compatibility
		equal(table.isfrozen(formats), true)
		for version = 0, 23 do
			equal(formats.story(version), version >= 18 and version <= 21)
			equal(formats.save(version), version >= 8 and version <= 10)
		end
		for _, version in { "21", "10", math.huge, 0 / 0, 18.5, 8.5, {} } do
			equal(formats.story(version), false)
			equal(formats.save(version), false)
		end
		equal(formats.story(nil), false)
		equal(formats.save(nil), false)
	end)

	-- External functions ---------------------------------------------------

	test("external functions", function()
		local story = load("external")
		local message
		story:BindExternalFunction("message", function(text)
			message = `MESSAGE: {text}`
		end)
		story:BindExternalFunction("multiply", function(a, b)
			return a * b
		end)
		story:BindExternalFunction("times", function(count, text)
			return string.rep(text, count)
		end)
		equal(story:Continue(), "15\n")
		equal(story:Continue(), "knock knock knock\n")
		equal(message, "MESSAGE: hello world")
	end)

	test("external function values", function()
		local story = load("values")
		local results: { any } = {
			3,
			3.5,
			ink.float(3),
			ink.int(3.7),
			"text",
			true,
			ink.InkList.FromString("Colour.blue", story),
			story.variablesState.target,
		}
		local position = 0
		local received: { any }
		story:BindExternalFunction("give", function()
			position += 1
			return results[position]
		end)
		story:BindExternalFunction("take", function(...)
			received = { ... }
		end)
		for i, expected in
			{ "3", "3.5", "3", "3", "text", "true", "blue", "DivertTargetValue(elsewhere)" }
		do
			equal(story:ContinueMaximally(), `{expected}\n`)
			equal(position, i)
			equal(story.currentChoices[1].index, 1)
			story:ChooseChoiceIndex(1)
		end
		equal(received[1], 1)
		equal(received[2], 2.5)
		equal(received[3], "text")
		equal(received[4], true)
		equal(tostring(received[5]), "red")
	end)

	test("external function with a value that ink does not have", function()
		local story = load("values")
		story:BindExternalFunction("take", function() end)
		story:BindExternalFunction("give", function()
			return {}
		end)
		throws("Could not create ink value from returned object of type table", function()
			story:Continue()
		end)
	end)

	test("external function that returns nothing prints nothing", function()
		local story = load("values")
		story:BindExternalFunction("take", function() end)
		story:BindExternalFunction("give", function() end)
		equal(story:Continue(), "")
	end)

	test("errors in external functions reach the game, and the story still works", function()
		local story = load("external")
		story:BindExternalFunction("message", function()
			error("broken", 0)
		end)
		story:BindExternalFunction("multiply", function() end)
		story:BindExternalFunction("times", function() end)
		throws("broken", function()
			story:Continue()
		end)
		story:ResetState()
		story:UnbindExternalFunction("message")
		story:BindExternalFunction("message", function() end)
		story:ContinueMaximally()
		equal(story.canContinue, false)
	end)

	test("lookahead", function()
		local story = load("lookahead")
		local callCount = 0
		local function myAction()
			callCount += 1
		end
		story:BindExternalFunction("myAction", myAction, true)
		story:ContinueMaximally()
		equal(callCount, 2)

		callCount = 0
		story:ResetState()
		story:UnbindExternalFunction("myAction")
		story:BindExternalFunction("myAction", myAction)
		equal(story:Continue(), "One\n")
		equal(callCount, 0)
		equal(story:Continue(), "Two\n")
		equal(callCount, 1)

		local glue = load("lookahead-glue")
		glue:BindExternalFunction("myAction", function() end)
		equal(glue:ContinueMaximally(), "One\nTwo\n")
	end)

	test("external functions in the text of a choice have to be safe", function()
		local story = load("external-in-string")
		local messages = {}
		story.onError = function(message, errorType)
			table.insert(messages, `{errorType} {message}`)
		end
		story:BindExternalFunction("name", function()
			return "Ann"
		end)
		story:Continue()
		equal(#messages, 1)
		equal(string.find(messages[1], "lookaheadSafe", 1, true) ~= nil, true)

		story:ResetState()
		story:UnbindExternalFunction("name")
		story:BindExternalFunction("name", function()
			return "Ann"
		end, true)
		story:Continue()
		equal(story.currentChoices[1].text, "Hello Ann")
	end)

	test("binding checks", function()
		local story = load("external")
		throws("Missing function binding for externals: 'message', 'multiply', 'times'", function()
			story:Continue()
		end)
		story:BindExternalFunction("message", function() end)
		throws("already been bound", function()
			story:BindExternalFunction("message", function() end)
		end)
		throws("has not been bound", function()
			story:UnbindExternalFunction("other")
		end)
	end)

	test("fallbacks", function()
		local story = load("fallback")
		throws("Missing function binding for external: 'help'", function()
			story:ValidateExternalBindings()
		end)
		story.allowExternalFunctionFallbacks = true
		equal(story:Continue(), "fallback 2\n")

		local other = load("external")
		other.allowExternalFunctionFallbacks = true
		throws("no fallback ink function found", function()
			other:Continue()
		end)
	end)

	-- Variables ------------------------------------------------------------

	test("get and set variables", function()
		local story = load("variables")
		equal(story:ContinueMaximally(), "5\n")
		equal(story.variablesState["x"], 5)
		for _, pair in { { 10, "10" }, { 8.5, "8.5" }, { "a string", "a string" } } do
			story.variablesState.x = pair[1]
			story:ChooseChoiceIndex(1)
			equal(story:ContinueMaximally(), `{pair[2]}\n`)
			equal(story.variablesState.x, pair[1])
		end
		equal(story.variablesState.z, nil)
		throws("Invalid value passed to VariableState", function()
			story.variablesState.x = {}
		end)
		throws("Cannot pass nil", function()
			story.variablesState.x = nil
		end)
		throws("hasn't been declared", function()
			story.variablesState.z = 1
		end)
	end)

	test("story instances keep independent variables, visits and once-only choices", function()
		local source = [[
VAR coins = 5
-> shop
=== shop ===
Balance {coins}
* [Buy]
    ~ coins -= 2
    -> END
+ [Leave]
    -> DONE
]]
		local json = ink.Compiler.new(source, { countAllVisits = true }):Compile():ToJson()
		local a, b = ink.Story.new(json), ink.Story.new(json)
		equal(a:ContinueMaximally(), "Balance 5\n")
		equal(b:ContinueMaximally(), "Balance 5\n")
		a:ChooseChoiceIndex(1)
		a:ContinueMaximally()
		equal(a.canContinue, false)
		equal(a.variablesState.coins, 3)
		a:ChoosePathString("shop")
		equal(a:ContinueMaximally(), "Balance 3\n")
		equal(a.state:VisitCountAtPathString("shop"), 2)
		equal(#a.currentChoices, 1)
		equal(a.currentChoices[1].text, "Leave")
		b.variablesState.coins = 8
		a:ResetState()
		equal(a.state:VisitCountAtPathString("shop"), 0)
		equal(a:ContinueMaximally(), "Balance 5\n")
		equal(a.currentChoices[1].text, "Buy")
		equal(b.state:VisitCountAtPathString("shop"), 1)
		equal(b.currentChoices[1].text, "Buy")
		b:ChooseChoiceIndex(2)
		b:ContinueMaximally()
		equal(b.variablesState.coins, 8)
	end)

	test("changing a global does not regenerate a pending choice", function()
		local source = [[
VAR coins = 5
-> shop
=== shop ===
+ {coins >= 5} [Buy {coins}]
    Price {coins}
    -> END
+ [Leave]
    -> END
]]
		local story = ink.Compiler.new(source):Compile()
		story:ContinueMaximally()
		story.variablesState.coins = 1
		equal(story.currentChoices[1].text, "Buy 5")
		story:ChooseChoiceIndex(1)
		equal(story:ContinueMaximally(), "Price 1\n")
		story:ChoosePathString("shop")
		story:ContinueMaximally()
		equal(#story.currentChoices, 1)
		equal(story.currentChoices[1].text, "Leave")
	end)

	test("number types of variables", function()
		local story = load("variables")
		local function saved(): string
			return string.match(story.state:ToJson(), '"variablesState":{(.-)}') :: string
		end
		story.variablesState.f = 2
		equal(saved(), '"f":2.0')
		story.variablesState.f = ink.int(2)
		equal(saved(), '"f":2')
		story.variablesState.f = 1.5
		story.variablesState.x = ink.float(5)
		equal(saved(), '"x":5.0')
		story.variablesState.x = 2 ^ 40
		equal(saved(), '"x":1.0995116E+12')
		story.variablesState.x = 0 / 0
		equal(saved(), '"x":0.0')
		story.variablesState.x = -math.huge
		equal(saved(), '"x":-3.4E+38')
	end)

	test("iterate over variables", function()
		local names = {}
		for name, value in load("variables").variablesState do
			table.insert(names, `{name}={value}`)
		end
		same(names, { "x=5", "f=1.5", "s=text", "b=true", "Colour=red" })
	end)

	test("observe variables", function()
		local story = load("observer")
		local value, callCount = 0, 0
		local function observer(name, newValue)
			equal(name, "testVar")
			value = newValue
			callCount += 1
		end
		story:ObserveVariable("testVar", observer)
		story:ContinueMaximally()
		equal(value, 15)
		equal(callCount, 1)
		equal(#story.currentChoices, 1)
		story:ChooseChoiceIndex(1)
		story:Continue()
		equal(value, 25)
		equal(callCount, 2)

		-- A change by the game is reported at once.
		story.variablesState.testVar = 30
		equal(value, 30)
		equal(callCount, 3)
		-- So is an assignment of the same value, as in the official runtime.
		story.variablesState.testVar = 30
		equal(callCount, 4)

		story:RemoveVariableObserver(observer, "testVar")
		story.variablesState.testVar = 31
		equal(callCount, 4)
		throws("wasn't declared", function()
			story:ObserveVariable("nothing", observer)
		end)
	end)

	test("several observers", function()
		local story = load("observer")
		local calls: { string } = {}
		local function first(name)
			table.insert(calls, `first {name}`)
			-- Removing an observer while it runs does not skip others.
			story:RemoveVariableObserver(nil, name)
		end
		local function second(name)
			table.insert(calls, `second {name}`)
		end
		story:ObserveVariables({ "testVar", "testVar2" }, first)
		story:ObserveVariable("testVar", second)
		story:ContinueMaximally()
		same(calls, { "first testVar", "second testVar", "first testVar2" })
		story.variablesState.testVar = 1
		equal(#calls, 3)

		story:ObserveVariables({ "testVar", "testVar2" }, second)
		story:RemoveVariableObserver(second)
		story.variablesState.testVar = 2
		equal(#calls, 3)
	end)

	-- Functions and paths --------------------------------------------------

	test("evaluate functions", function()
		local story = load("functions")
		local result, text = story:EvaluateFunction("func1")
		equal(text, "This is a function\n")
		equal(result, 5)
		equal(story:Continue(), "One\n")

		result, text = story:EvaluateFunction("func2")
		equal(text, "This is a function without a return value\n")
		equal(result, nil)
		equal(story:Continue(), "Two\n")

		result, text = story:EvaluateFunction("add", 1, 2)
		equal(text, "x = 1, y = 2\n")
		equal(result, 3)
		equal(story:Continue(), "Three\n")

		equal(story:EvaluateFunction("target"), "somewhere.here")
		equal(story:EvaluateFunction("half", 3), 1)
		equal(story:EvaluateFunction("half", ink.float(3)), 1.5)
		equal(story:HasFunction("add"), true)
		equal(story:HasFunction("subtract"), false)
		throws("Function doesn't exist: 'subtract'", function()
			story:EvaluateFunction("subtract")
		end)
		throws("must be a number, string, boolean or InkList", function()
			story:EvaluateFunction("half", nil)
		end)
	end)

	test("a function does not change the state of the story", function()
		local story = load("function-state")
		equal(story:Continue(), "Start\n")
		equal(story:Continue(), "In tunnel.\n")
		equal(story:EvaluateFunction("function_to_evaluate"), "RIGHT")
		equal(story.currentText, "In tunnel.\n")
		equal(story:Continue(), "End\n")
	end)

	test("nested calls between game and story", function()
		local story = load("nested")
		story:BindExternalFunction("gameInc", function(x: number)
			return (story:EvaluateFunction("inkInc", x + 1))
		end)
		local result, text = story:EvaluateFunction("topExternal", 5)
		equal(result, 7)
		equal(text, "In top external\n")
	end)

	test("choose a path", function()
		local story = load("functions")
		story:ChoosePathString("knot", nil, 1, "two")
		equal(story:Continue(), "Knot 1 two\n")
		throws("Failed to find content at path 'nowhere'", function()
			story:ChoosePathString("nowhere")
		end)

		local reset = load("path-reset")
		equal(reset:Continue(), "The first line.\n")
		throws("Story was running a function", function()
			reset:ChoosePathString("SomewhereElse", false)
		end)
		reset:ChoosePathString("SomewhereElse")
		equal(reset:ContinueMaximally(), "somewhere else\n")
	end)

	test("visit counts", function()
		local story = load("visits")
		local function counts(first: number, second: number)
			equal(story.state:VisitCountAtPathString("TestKnot"), first)
			equal(story.state:VisitCountAtPathString("TestKnot2"), second)
		end
		counts(0, 0)
		story:ChoosePathString("TestKnot")
		counts(1, 0)
		story:Continue()
		counts(1, 0)
		story:ChooseChoiceIndex(1)
		counts(1, 0)
		story:Continue()
		counts(1, 1)
	end)

	test("choices", function()
		local story = load("flows")
		story:ChoosePathString("red")
		equal(story.canContinue, true)
		equal(#story.currentChoices, 0)
		story:ContinueMaximally()
		equal(#story.currentChoices, 2)
		equal(story.currentChoices[2].index, 2)
		for _, index in { 0, 3, 1.5, -1 } do
			throws("choice out of range", function()
				story:ChooseChoiceIndex(index)
			end)
		end
		throws("choice out of range", function()
			story:ChooseChoiceIndex("1")
		end)
		throws("choice out of range", function()
			story:ChooseChoiceIndex(nil)
		end)
	end)

	test("events", function()
		local story = load("functions")
		local events: { string } = {}
		story.onDidContinue = function()
			table.insert(events, "continue")
		end
		story.onMakeChoice = function(choice)
			table.insert(events, `choice {choice.text}`)
		end
		story.onEvaluateFunction = function(name, arguments)
			table.insert(events, `evaluate {name} {table.concat(arguments, " ")}`)
		end
		story.onCompleteEvaluateFunction = function(name, arguments: { any }, text, result)
			table.insert(events, `complete {name} {#arguments} {text}{result}`)
		end
		story.onChoosePathString = function(path, arguments)
			table.insert(events, `path {path} {table.concat(arguments, " ")}`)
		end
		story:EvaluateFunction("add", 1, 2)
		story:ChoosePathString("knot", true, 3, 4)
		story:Continue()
		same(events, {
			"evaluate add 1 2",
			"continue",
			"complete add 2 x = 1, y = 2\n3",
			"path knot 3 4",
			"continue",
		})

		local other = load("observer")
		local chosen
		other.onMakeChoice = function(choice)
			chosen = choice.text
		end
		other:ContinueMaximally()
		other:ChooseChoiceIndex(1)
		equal(chosen, "choice")
	end)

	-- Tags -----------------------------------------------------------------

	test("tags", function()
		local story = load("tags")
		local globalTags = { "author: Joe", "title: My Great Story" }
		same(story.globalTags, globalTags)
		equal(story:Continue(), "This is the content\n")
		same(story.currentTags, globalTags)
		same(story:TagsForContentAtPath("knot"), { "knot tag" })
		same(story:TagsForContentAtPath("knot.stitch"), { "stitch tag" })
		throws("Tag contained non-text content", function()
			story:TagsForContentAtPath("dynamic")
		end)
		story:ChoosePathString("knot")
		equal(story:Continue(), "Knot content\n")
		same(story.currentTags, { "knot tag" })
		equal(story:Continue(), "")
		same(story.currentTags, { "end of knot tag" })
		equal(load("functions").globalTags, nil)
	end)

	-- Flows ----------------------------------------------------------------

	test("flows share globals and visits but keep their own output and choices", function()
		local source = [[
VAR coins = 5
=== pier ===
Pier {coins}
+ [Pay]
    ~ coins -= 1
    -> END
=== shop ===
Shop {coins}
+ [Buy]
    ~ coins -= 2
    -> END
]]
		local story = ink.Compiler.new(source, { countAllVisits = true }):Compile()
		story:SwitchFlow("Red")
		story:ChoosePathString("pier")
		equal(story:ContinueMaximally(), "Pier 5\n")
		story.variablesState.coins = 45
		story:SwitchFlow("Blue")
		story:ChoosePathString("shop")
		equal(story:ContinueMaximally(), "Shop 45\n")
		equal(story.state:VisitCountAtPathString("pier"), 1)
		local saved = story.state:ToJson()
		story:ResetState()
		equal(story.currentFlowIsDefaultFlow, true)
		equal(#story.aliveFlowNames, 0)
		story.state:LoadJson(saved)
		equal(story.currentFlowName, "Blue")
		equal(story.currentChoices[1].text, "Buy")
		story:ChooseChoiceIndex(1)
		story:ContinueMaximally()
		story:SwitchFlow("Red")
		equal(story.currentText, "Pier 5\n")
		equal(story.currentChoices[1].text, "Pay")
		equal(story.variablesState.coins, 43)
	end)

	test("flows", function()
		local story = load("flows")
		equal(story:Continue(), "Default line 1\n")
		equal(story.currentFlowIsDefaultFlow, true)

		story:SwitchFlow("Blue Flow")
		story:ChoosePathString("blue")
		equal(story:Continue(), "Hello I'm blue\n")
		story:SwitchFlow("Red Flow")
		story:ChoosePathString("red")
		equal(story:Continue(), "Hello I'm red\n")
		equal(story.currentFlowName, "Red Flow")
		same(story.aliveFlowNames, { "Blue Flow", "Red Flow" })

		story:SwitchFlow("Blue Flow")
		equal(story.currentText, "Hello I'm blue\n")
		equal(story.currentChoices[1].text, "Thread 1 blue choice")
		story:SwitchFlow("Red Flow")
		equal(story.currentText, "Hello I'm red\n")
		equal(story.currentChoices[1].text, "Thread 1 red choice")

		local saved = story.state:ToJson()
		story:ChooseChoiceIndex(1)
		equal(story:ContinueMaximally(), "Thread 1 red choice\nAfter thread 1 choice (red)\n")
		story:ResetState()

		story.state:LoadJson(saved)
		equal(story.state:ToJson(), saved)
		story:ChooseChoiceIndex(2)
		equal(story:ContinueMaximally(), "Thread 2 red choice\nAfter thread 2 choice (red)\n")

		for i = 1, 2 do
			story.state:LoadJson(saved)
			story:SwitchFlow("Blue Flow")
			story:ChooseChoiceIndex(i)
			equal(
				story:ContinueMaximally(),
				`Thread {i} blue choice\nAfter thread {i} choice (blue)\n`
			)
		end

		story:RemoveFlow("Blue Flow")
		equal(story.currentFlowIsDefaultFlow, true)
		equal(story:Continue(), "Default line 2\n")
		throws("Cannot destroy default flow", function()
			story:RemoveFlow("DEFAULT_FLOW")
		end)
		story:SwitchFlow("Red Flow")
		story:SwitchToDefaultFlow()
		equal(story.currentText, "Default line 2\n")
	end)

	-- Saving ---------------------------------------------------------------

	test("a loaded choice keeps its temporary variables", function()
		local story = load("thread-choice")
		story:Continue()
		local saved = story.state:ToJson()
		story = load("thread-choice")
		local loads = 0
		story.state.onDidLoadState = function()
			loads += 1
		end
		story.state:LoadJson(saved)
		equal(loads, 1)
		story:ChooseChoiceIndex(1)
		equal(story:ContinueMaximally(), "A choice\nValue of local var is: 1\n")
		equal(story.hasWarning, false)
	end)

	test("saves from before there were flows", function()
		local story = load("thread-choice")
		story:ContinueMaximally()
		local saved = story.state:ToJson()
		local flow =
			string.match(saved, '^{"flows":{"DEFAULT_FLOW":{(.*)}},"currentFlowName"') :: string
		local rest = string.match(saved, '"currentFlowName":"DEFAULT_FLOW",(.*)$') :: string
		local old = "{"
			.. string.gsub(flow, '"callstack":', '"callstackThreads":', 1)
			.. ","
			.. string.gsub(rest, '"inkSaveVersion":10', '"inkSaveVersion":8')
		old = string.gsub(old, '"previousRandom":0,', "")
		local other = load("thread-choice")
		other.state:LoadJson(old)
		equal(other.state:ToJson(), saved)
	end)

	test("save in the background", function()
		local story = load("observer")
		equal(story:Continue(), "Hello world!\n")
		local before = story.state:ToJson()
		local copy = story:CopyStateForBackgroundThreadSave()
		throws("already in background saving mode", function()
			story:CopyStateForBackgroundThreadSave()
		end)
		throws("can't switch flow", function()
			story:SwitchFlow("other")
		end)
		equal(story:Continue(), "Hello world 2!\n")
		equal(story.variablesState.testVar, 15)
		equal(copy:ToJson(), before)
		story:BackgroundSaveComplete()

		local reference = load("observer")
		reference.state.storySeed = story.state.storySeed
		reference:ContinueMaximally()
		equal(story.state:ToJson(), reference.state:ToJson())
	end)

	test("flow names are escaped in saves", function()
		local story = load("flows")
		local name = 'a":1}, "storySeed": 5, "\\'
		story:SwitchFlow(name)
		local saved = story.state:ToJson()
		local other = load("flows")
		other.state:LoadJson(saved)
		equal(other.currentFlowName, name)
		equal(other.state:ToJson(), saved)
	end)

	test("invalid saves leave the state as it was", function()
		local story = load("flows")
		story:ChoosePathString("red")
		story:ContinueMaximally()
		local saved = story.state:ToJson()

		throws("can't load", function()
			story.state:LoadJson("")
		end)
		throws("can't load", function()
			story.state:LoadJson("{}")
		end)
		throws("isn't compatible", function()
			story.state:LoadJson((string.gsub(saved, '"inkSaveVersion":10', '"inkSaveVersion":7')))
		end)

		local changes = {
			{ '"storySeed":%d+', '"storySeed":"1"' },
			{ '"turnIdx":%-?%d+', '"turnIdx":1.5' },
			{ '"visitCounts":{.-}', '"visitCounts":[]' },
			{ '"visitCounts":{.-}', '"visitCounts":{"red":"many"}' },
			{ '"variablesState":{}', '"variablesState":1' },
			{ '"evalStack":%[%]', '"evalStack":{}' },
			{ '"evalStack":%[%]', '"evalStack":[{"unknown":1}]' },
			{ '"type":0', '"type":7' },
			{ '"exp":false', '"exp":0' },
			{ '"threads":%[.-%],"threadCounter"', '"threads":[],"threadCounter"' },
			{ '"targetPath":".-"', '"targetPath":2' },
			{ '"originalThreadIndex":%d+', '"originalThreadIndex":99' },
			{ '"choiceThreads":{', '"other":{' },
			{ '"flows":{', '"flows":{"x":[],' },
		}
		for _, change in changes do
			local invalid, count = string.gsub(saved, change[1], change[2])
			equal(count > 0, true)
			throws("can't load", function()
				story.state:LoadJson(invalid)
			end)
			equal(story.state:ToJson(), saved)
		end
	end)

	test("invalid stories", function()
		throws("ink version number not found", function()
			ink.Story.new("{}")
		end)
		throws("newer than the current version", function()
			ink.Story.new('{"inkVersion":22,"root":[null],"listDefs":{}}')
		end)
		throws("too old", function()
			ink.Story.new('{"inkVersion":17,"root":[null],"listDefs":{}}')
		end)
		throws("Root node for ink not found", function()
			ink.Story.new('{"inkVersion":21}')
		end)
		for _, text in
			{ "", "[", '{"a"', '{"a":', '{"a":tru}', '{"a":"\\x"}', '{"a":"', '{"a":1e}', "[1]" }
		do
			equal(pcall(ink.Story.new, text), false)
		end
	end)

	test("deeply nested JSON is an error", function()
		local text = `\{"inkVersion":21,"root":{string.rep("[", 1000000)}`
		equal(pcall(ink.Story.new, text), false)
	end)

	test("byte order mark", function()
		local story = ink.Story.new("\239\187\191" .. stories.functions)
		equal(story:Continue(), "One\n")
	end)

	-- Running --------------------------------------------------------------

	test("time limit", function()
		local story = load("endless")
		story:ContinueAsync(1)
		equal(story.asyncContinueComplete, false)
		throws("in the middle of a ContinueAsync", function()
			return story.currentText
		end)
		throws("in the middle of a ContinueAsync", function()
			story:ChoosePathString("loop")
		end)
		story:ContinueAsync(1)
		equal(story.asyncContinueComplete, false)

		local other = load("functions")
		repeat
			other:ContinueAsync(1000)
		until other.asyncContinueComplete
		equal(other.currentText, "One\n")
	end)

	test("time limit with endless recursion", function()
		local story = load("recursion")
		for _ = 1, 3 do
			story:ContinueAsync(1)
		end
		equal(story.asyncContinueComplete, false)
	end)

	test("continue at the end", function()
		local story = load("functions")
		story:ContinueMaximally()
		throws("should check canContinue", function()
			story:Continue()
		end)
		story:ResetState()
		equal(story:Continue(), "One\n")
		story.state:ForceEnd()
		equal(story.canContinue, false)
	end)

	test("errors without a handler", function()
		local story = load("story-error")
		equal(story:Continue(), "Fine.\n")
		story:ChooseChoiceIndex(1)
		throws("assign an error handler to story.onError", function()
			story:ContinueMaximally()
		end)
		equal(story.hasError, true)
		equal(#story.currentErrors, 1)
		equal(story.canContinue, false)
	end)

	test("errors with a handler", function()
		local story = load("story-error")
		local messages = {}
		story.onError = function(message, errorType)
			table.insert(messages, errorType)
			equal(string.find(message, "RUNTIME ERROR: ", 1, true), 1)
		end
		story:Continue()
		story:ChooseChoiceIndex(1)
		story:ContinueMaximally()
		same(messages, { "Error" })
		equal(story.hasError, false)
		equal(story.canContinue, false)
	end)

	test("warnings", function()
		local story = load("warning")
		local types = {}
		story.onError = function(message, errorType)
			table.insert(types, errorType)
			equal(string.find(message, "Variable not found: 'y'", 1, true) ~= nil, true)
		end
		equal(story:ContinueMaximally(), "0\n")
		equal(types[1], "Warning")
	end)

	test("division by zero", function()
		local story = load("error")
		story:BindExternalFunction("unused", function() end)
		throws("divide by zero", function()
			story:ContinueMaximally()
		end)
	end)

	-- Lists ----------------------------------------------------------------

	test("lists", function()
		local story = load("lists")
		local red = ink.InkList.FromString("red", story)
		local green = ink.InkList.FromString("Colour.green", story)
		local blue = ink.InkList.FromString("blue", story)
		-- As in the official runtime, only a list that was created for a LIST
		-- or came from the story knows the other items of that LIST.
		equal(tostring(red.inverse), "")
		local both = ink.InkList.new("Colour", story):Union(red):Union(green)
		equal(tostring(both), "red, green")
		equal(both.Count, 2)
		equal(#both, 2)
		equal(both.maxItem.fullName, "Colour.green")
		equal(both.minItem.itemName, "red")
		equal(both.singleItem.itemName, "red")
		equal(ink.InkList.new().singleItem, nil)
		equal(red.singleItem.value, 1)
		equal(blue.singleItem.value, 5)
		equal(tostring(both.inverse), "blue")
		equal(tostring(both.all), "red, green, blue")
		equal(tostring(both:Without(red)), "green")
		equal(tostring(both:Intersect(red)), "red")
		equal(both:HasIntersection(blue), false)
		equal(both:Contains(red), true)
		equal(both:Contains("green"), true)
		equal(both:Contains("blue"), false)
		equal(both:ContainsItemNamed("red"), true)
		equal(both:ContainsItem(blue.singleItem), false)
		equal(blue:GreaterThan(both), true)
		equal(blue:GreaterThanOrEquals(both), true)
		equal(red:LessThan(blue), true)
		equal(red:LessThanOrEquals(red), true)
		equal(red:Equals(ink.InkList.FromString("red", story)), true)
		equal(red:Equals(green), false)
		equal(red == green, false)
		equal(tostring(both:MaxAsList()), "green")
		equal(tostring(both:MinAsList()), "red")
		equal(tostring(both.all:ListWithSubRange(2, 5)), "green, blue")
		equal(tostring(both.all:ListWithSubRange(green, green)), "green")
		equal(both.originOfMaxItem.name, "Colour")
		same(both.originNames, { "Colour", "Colour" })

		local list = ink.InkList.new("Colour", story)
		equal(list.Count, 0)
		list:AddItem("blue")
		list:AddItem(red.singleItem)
		equal(tostring(list), "red, blue")
		list:RemoveItem(red.singleItem)
		equal(tostring(list), "blue")
		throws("Could not find the InkListItem", function()
			ink.InkList.FromString("purple", story)
		end)

		story.variablesState.chosen = list
		equal(story:Continue(), "blue\n")
		-- The story has its own copy of a list.
		list:AddItem("red")
		equal(tostring(story.variablesState.chosen), "blue")

		local names = {}
		for _, item in both do
			table.insert(names, item.fullName)
		end
		same(names, { "Colour.red", "Colour.green" })
		equal(ink.InkList.is(both), true)
		equal(ink.InkList.is({}), false)
	end)

	test("list errors and comparisons", function()
		local story = load("lists")
		local red = ink.InkList.FromString("red", story)
		local small = ink.InkList.FromString("small", story)
		local empty = ink.InkList.new()
		equal(ink.InkList.FromString("", story).Count, 0)
		throws("origin could not be found", function()
			ink.InkList.new("Nothing", story)
		end)
		throws("new list definition", function()
			ink.InkList.new("Colour", story):AddItem(small.singleItem)
		end)
		throws("isn't known to any list definitions", function()
			ink.InkList.new("Colour", story):AddItem("small")
		end)
		local mixed = ink.InkList.new("Colour", story)
		mixed:AddItem("small", story)
		equal(tostring(mixed), "small")
		equal(red:HasIntersection(red), true)
		equal(empty:Contains(red), false)
		equal(red:Contains(empty), false)
		equal(empty:GreaterThan(red), false)
		equal(red:GreaterThan(empty), true)
		equal(red:GreaterThanOrEquals(empty), true)
		equal(empty:GreaterThanOrEquals(red), false)
		equal(empty:LessThan(red), true)
		equal(red:LessThan(empty), false)
		equal(empty:LessThanOrEquals(red), true)
		equal(red:LessThanOrEquals(empty), false)
		equal(empty.maxItem, nil)
		equal(empty.originOfMaxItem, nil)
		equal(empty:MaxAsList().Count, 0)
		equal(red:Equals("red"), false)
	end)

	test("a save from a story that has changed", function()
		local story = load("flows")
		story:ChoosePathString("red")
		story:ContinueMaximally()
		local saved = string.gsub(story.state:ToJson(), '"cPath":"[^"]*"', '"cPath":"removed"')
		story.state:LoadJson(saved)
		equal(story.hasWarning, true)
		equal(string.find(story.currentWarnings[1], "Has the story changed", 1, true) ~= nil, true)
	end)

	test("read counts of variables and paths during a background save", function()
		local story = load("visits")
		story:ChoosePathString("TestKnot")
		story:Continue()
		local copy = story:CopyStateForBackgroundThreadSave()
		story:ChooseChoiceIndex(1)
		story:Continue()
		equal(story.state:VisitCountAtPathString("TestKnot2"), 1)
		equal(copy:VisitCountAtPathString("TestKnot2"), 0)
		throws("Content at path not found", function()
			story.state:VisitCountAtPathString("TestKnot2.0")
		end)
		story:BackgroundSaveComplete()
		equal(story.state:VisitCountAtPathString("TestKnot2"), 1)
	end)

	test("a single Continue finishes a time-limited one", function()
		local story = load("functions")
		for _ = 1, 100 do
			story:ContinueAsync(1e-9)
			if not story.asyncContinueComplete then
				break
			end
			story:ResetState()
		end
		equal(story:Continue(), "One\n")
		equal(story.asyncContinueComplete, true)
	end)

	test("binding checked during the story", function()
		-- Bindings are checked once. A function can be unbound after that.
		local story = load("values")
		story:BindExternalFunction("give", function()
			return 1
		end)
		story:BindExternalFunction("take", function() end)
		story:ContinueMaximally()
		story:UnbindExternalFunction("give")
		story:ChooseChoiceIndex(1)
		throws("has not been bound (and ink fallbacks disabled)", function()
			story:Continue()
		end)
		story.allowExternalFunctionFallbacks = true
		story:ResetState()
		throws("fallback ink function could not be found", function()
			story:Continue()
		end)
	end)

	-- Other ----------------------------------------------------------------

	test("state properties", function()
		local story = load("functions")
		local state = story.state
		equal(state.currentTurnIndex, -1)
		equal(state.callstackDepth, 1)
		equal(state.currentPathString, "0")
		equal(state.previousPathString, nil)
		story:Continue()
		equal(state.currentText, "One\n")
		equal(story.state.previousPathString ~= nil, true)
		equal(story.state.storySeed >= 0 and story.state.storySeed < 100, true)
	end)

	test("outline", function()
		local story = load("functions")
		local outline = story:BuildStringOfHierarchy()
		equal(string.find(outline, "<---", 1, true) ~= nil, true)
		equal(string.find(outline, "somewhere", 1, true) ~= nil, true)
	end)

	test("unknown and read-only properties", function()
		local story = load("functions")
		throws("", function()
			story.currentText = "changed"
		end)
		throws("", function()
			story.canContinue = true
		end)
	end)

	test("long runs of spaces are handled in linear time", function()
		local story = load("variables")
		story.variablesState.x = string.rep(" ", 200000) .. "x" .. string.rep(" \t", 100000)
		local start = os.clock()
		equal(story:Continue(), "x\n")
		equal(os.clock() - start < 1, true)
	end)
end
