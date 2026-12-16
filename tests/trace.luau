--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Records what a story does, in the same way as tools/reference/Cases.cs does
-- with the official runtime.

local MAX_TURNS = 20
local MAX_LINES = 400

local ESCAPES = { ["\\"] = "\\\\", ["\n"] = "\\n", ["\t"] = "\\t", ['"'] = '\\"' }

local function quote(text: string): string
	return '"' .. string.gsub(text, '[\\\n\t"]', ESCAPES) .. '"'
end

local function quoteAll(texts: { string }): string
	local quoted = {}
	for _, text in texts do
		table.insert(quoted, quote(text))
	end
	return table.concat(quoted, " ")
end

local function checksum(text: string): number
	local sum = 0
	for i = 1, #text do
		sum = (sum * 31 + string.byte(text, i)) % 2147483647
	end
	return sum
end

local function run(record: { string }, story: any, input: { number }, seed: number, reload: boolean)
	table.insert(record, `run {seed}`)
	story.allowExternalFunctionFallbacks = true
	story.state.storySeed = seed
	story.onError = function(message: string, errorType: string)
		table.insert(record, `{errorType} {quote(message)}`)
	end

	local random, lines = seed, 0
	local ok, problem = pcall(function()
		for turn = 1, MAX_TURNS do
			while story.canContinue do
				lines += 1
				if lines > MAX_LINES then
					break
				end
				table.insert(record, `text {quote(story:Continue())}`)
				if #story.currentTags > 0 then
					table.insert(record, `tags {quoteAll(story.currentTags)}`)
				end
			end

			local choices = story.currentChoices
			for _, choice in choices do
				local tags = if choice.tags then ` tags {quoteAll(choice.tags)}` else ""
				table.insert(record, `choice {quote(choice.text)}{tags}`)
			end

			local saved = story.state:ToJson()
			table.insert(record, `state {saved}`)
			if reload then
				story.state:LoadJson(saved)
				choices = story.currentChoices
			end
			if #choices == 0 or lines > MAX_LINES then
				break
			end

			random = (random * 171 + 11213) % 53125
			local index = input[turn] or random % #choices + 1
			if index < 1 or index > #choices then
				index = random % #choices + 1
			end
			table.insert(record, `choose {index}`)
			story:ChooseChoiceIndex(index)
		end
	end)
	if not ok then
		table.insert(record, "exception")
	end
	return problem
end

-- Calls the functions f0, f1 and so on, for stories that have them.
local function runFunctions(record: { string }, story: any)
	story.onError = function(message: string, errorType: string)
		table.insert(record, `{errorType} {quote(message)}`)
	end
	local i = 0
	while story:HasFunction(`f{i}`) do
		story:ResetState()
		story.state.storySeed = i
		local position = #record + 1
		local ok, _, text = pcall(story.EvaluateFunction, story, `f{i}`)
		table.insert(record, position, if ok then `f{i} {quote(text)}` else `f{i} exception`)
		i += 1
	end
end

-- Returns the record, and the message of the last error that was thrown.
return function(newStory: () -> any, input: { number }): (string, string?)
	local record: { string } = {}
	local loaded, story = pcall(newStory)
	if not loaded then
		return "does not load\n", tostring(story)
	end
	table.insert(record, `story {story:ToJson()}`)
	if story.globalTags then
		table.insert(record, `global tags {quoteAll(story.globalTags)}`)
	end

	table.insert(record, `outline {checksum(story:BuildStringOfHierarchy())}`)

	local problem = run(record, story, input, 1, false)
	problem = run(record, newStory(), {}, 2, false) or problem
	problem = run(record, newStory(), input, 3, true) or problem
	runFunctions(record, newStory())
	return table.concat(record, "\n") .. "\n", if problem then tostring(problem) else nil
end
