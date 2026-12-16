--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Compiles a story, repeats the choices made so far and prints the result as
-- JSON. `request` and `load` are defined above this code.

local ink = load("init")
local SimpleJson = load("SimpleJson")

local MAX_LINES = 500

local diagnostics, turns, problems = {}, {}, {}
local failure, limited = nil, false

local function report(message, severity)
	local line, text = string.match(message, "^%u+: line (%d+): (.*)")
	table.insert(diagnostics, {
		line = tonumber(line) or 1,
		message = text or message,
		severity = severity,
	})
end

local story = ink.Compiler.new(request.source, { errorHandler = report }):Compile()

local function readTurn()
	local lines = {}
	local turn = { lines = lines, choice = nil }
	table.insert(turns, turn)
	while story.canContinue and not failure do
		story:Continue()
		local text = string.gsub(story.currentText, "\n$", "")
		if text ~= "" or #story.currentTags > 0 then
			table.insert(lines, { text = text, tags = story.currentTags })
		end
		if #lines >= MAX_LINES then
			limited = true
			failure = `The story printed {MAX_LINES} lines without a choice.`
		end
	end
	return turn
end

if story then
	story.allowExternalFunctionFallbacks = true
	story.state.storySeed = request.seed
	story.onError = function(message, severity)
		if severity == "Error" then
			failure = failure or message
		else
			table.insert(problems, message)
		end
	end
	local ok, message = pcall(function()
		local turn = readTurn()
		for _, step in request.steps do
			-- After an edit, stop at the first choice that is not there any more.
			local choice = story.currentChoices[step.index]
			if failure or not choice or choice.text ~= step.text then
				break
			end
			turn.choice = choice.text
			story:ChooseChoiceIndex(step.index)
			turn = readTurn()
		end
	end)
	if not ok then
		failure = failure or tostring(message)
	end
end

local writer = SimpleJson.newWriter()

local function write(value)
	if type(value) == "string" then
		SimpleJson.writeString(writer, value)
	elseif type(value) == "number" then
		SimpleJson.writeInt(writer, value)
	elseif type(value) == "boolean" then
		SimpleJson.writeBool(writer, value)
	elseif value[1] ~= nil or next(value) == nil then
		SimpleJson.arrayStart(writer)
		for _, item in ipairs(value) do
			write(item)
		end
		SimpleJson.arrayEnd(writer)
	else
		SimpleJson.objectStart(writer)
		for name, item in value do
			SimpleJson.property(writer, name)
			write(item)
		end
		SimpleJson.objectEnd(writer)
	end
end

local choices, variables = {}, {}
if story then
	for _, choice in if failure then {} else story.currentChoices do
		table.insert(choices, { text = choice.text, tags = choice.tags or {} })
	end
	for name, value in story.variablesState do
		table.insert(variables, { name = name, value = tostring(value) })
	end
end
write({
	compiled = story ~= nil,
	diagnostics = diagnostics,
	turns = turns,
	choices = choices,
	variables = variables,
	warnings = problems,
	failure = failure,
	limited = limited,
})
print(SimpleJson.finish(writer))
