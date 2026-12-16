--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Language = require("./Language")

local Preview = {}
export type Step = { index: number, text: string }
export type Session = {
	story: any,
	lines: { { text: string, tags: { string } } },
	path: { Step },
	replay: { Step },
	busy: boolean,
	slices: number,
	failure: string?,
	warnings: { string },
}

function Preview.start(story: any, replay: { Step }?): Session
	local session: Session = {
		story = story,
		lines = {},
		path = {},
		replay = replay or {},
		busy = true,
		slices = 0,
		warnings = {},
	}
	story.allowExternalFunctionFallbacks = true
	story.onError = function(message: string, severity: string)
		if severity == "Error" then
			session.failure = message
		else
			table.insert(session.warnings, message)
		end
	end
	return session
end

function Preview.choose(session: Session, index: number)
	local story = session.story
	local choice = story.currentChoices[index]
	if not choice or session.busy or session.failure then
		return
	end
	table.insert(session.path, { index = index, text = choice.text })
	table.insert(session.lines, { text = "› " .. choice.text, tags = choice.tags or {} })
	story:ChooseChoiceIndex(index)
	session.busy = true
	session.slices = 0
end

-- Recompile after an edit, then follow the same choices until a choice
-- changes. Never apply a save from a different compiled story.
local function advance(session: Session)
	local story = session.story
	if story.canContinue then
		story:ContinueAsync(3)
		if story.asyncContinueComplete and not session.failure then
			local text = string.gsub(story.currentText, "\n$", "")
			if text ~= "" or #story.currentTags > 0 then
				table.insert(session.lines, { text = text, tags = table.clone(story.currentTags) })
			end
		end
		if story.canContinue then
			return
		end
	end
	session.busy = false
	local step = session.replay[#session.path + 1]
	local choice = if step then story.currentChoices[step.index] else nil
	if choice and choice.text == step.text then
		Preview.choose(session, step.index)
	else
		session.replay = {}
	end
end

function Preview.tick(session: Session)
	if not session.busy then
		return
	end
	local start = os.clock()
	repeat
		session.slices += 1
		if session.slices > 300 or #session.lines >= 500 then
			session.failure = Language.text("limit")
		else
			local ok, problem = pcall(advance, session)
			if not ok then
				session.failure = tostring(problem)
			end
		end
		if session.failure then
			session.busy = false
		end
	until not session.busy or os.clock() - start >= 0.005
end

function Preview.inspect(session: Session): { { string } }
	local story = session.story
	local state = story.state
	local fields = {
		{ Language.text("turn"), tostring(state.currentTurnIndex + 1) },
		{ Language.text("flow"), state.currentFlowName },
		{
			Language.text("path"),
			state.currentPathString or state.previousPathString or Language.text("pathEnd"),
		},
		{ Language.text("choiceCount"), tostring(#story.currentChoices) },
	}
	for name, value in story.variablesState do
		table.insert(fields, { name, tostring(value) })
	end
	return fields
end

return Preview
