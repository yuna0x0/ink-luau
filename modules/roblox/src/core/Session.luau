--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Plays a story for one player, one turn at a time. A turn is all lines up to
-- the next choices or the end of the content. The work is spread over several
-- calls of `step`, so a long or endless turn does not hold up the game.

-- A line of text with its tags
export type Line = { text: string, tags: { string } }
-- A choice. `index` is the value to send back.
export type Choice = { index: number, text: string, tags: { string } }
-- The lines up to the next choices, and these choices
export type Turn = { id: number, lines: { Line }, choices: { Choice } }
export type Saved = { state: string, lines: { Line } }
export type Event = "turn" | "stopped" | "failed"

export type Session = {
	story: any,
	-- idle: no conversation. running: working on a turn. waiting: for a choice.
	status: "idle" | "running" | "waiting",
	turn: Turn?,
	stepping: boolean,

	_create: () -> any,
	_onWarning: (string) -> (),
	_lines: { Line },
	_checkpoint: Saved,
	_lastTurn: number,
	_spent: number,
	_stopping: boolean,
	_failure: string?,
}

local Session = {}

-- Limits for one turn
Session.MAX_SECONDS = 2
Session.MAX_LINES = 500

local function build(session: Session)
	local story = session._create()
	story.onError = function(message: string, severity: string)
		if severity == "Error" then
			session._failure = session._failure or message
		else
			session._onWarning(message)
		end
	end
	session.story = story
end

-- `create` returns a new story with everything bound to it. It runs again after
-- a failed turn.
function Session.new(create: () -> any, onWarning: (string) -> ()): Session
	local session: Session = {
		story = nil,
		status = "idle",
		stepping = false,
		_create = create,
		_onWarning = onWarning,
		_lines = {},
		_checkpoint = { state = "", lines = {} },
		_lastTurn = 0,
		_spent = 0,
		_stopping = false,
	}
	build(session)
	return session
end

local function collect(session: Session)
	local story = session.story
	local text = string.gsub(story.currentText, "\n$", "")
	local tags = table.clone(story.currentTags)
	if text ~= "" or #tags > 0 then
		table.insert(session._lines, { text = text, tags = tags })
	end
end

-- Whether the turn is complete
local function run(session: Session, finish: number): boolean
	local story = session.story
	while not session._failure do
		if story.asyncContinueComplete and (session._stopping or not story.canContinue) then
			return true
		end
		story:ContinueAsync(math.max(0.5, (finish - os.clock()) * 1000))
		if story.asyncContinueComplete and not session._failure then
			collect(session)
			if #session._lines > Session.MAX_LINES then
				session._failure = `A turn has more than {Session.MAX_LINES} lines.`
			end
		end
		if os.clock() >= finish then
			break
		end
	end
	return false
end

local function endTurn(session: Session): Event
	if session._stopping then
		session.status = "idle"
		return "stopped"
	end
	local choices: { Choice } = {}
	for _, choice in session.story.currentChoices do
		table.insert(choices, {
			index = choice.index,
			text = choice.text,
			tags = table.clone(choice.tags or {}),
		})
	end
	session._lastTurn += 1
	session.turn = { id = session._lastTurn, lines = session._lines, choices = choices }
	session.status = if #choices > 0 then "waiting" else "idle"
	return "turn"
end

-- Works on the current turn for about this long. Returns an event when the turn
-- is over. After "failed" the story is as it was before the turn, and the
-- second result is the reason. What the story already did to the game stays.
function Session.step(session: Session, milliseconds: number): (Event?, string?)
	if session.status ~= "running" or session.stepping then
		return nil, nil
	end
	local start = os.clock()
	session.stepping = true
	local ok, result = pcall(run, session, start + milliseconds / 1000)
	session.stepping = false
	session._spent += os.clock() - start
	if not ok then
		session._failure = session._failure or tostring(result)
	elseif not session._failure then
		if result then
			return endTurn(session), nil
		elseif session._spent > Session.MAX_SECONDS then
			session._failure = `A turn took more than {Session.MAX_SECONDS} seconds.`
		else
			return nil, nil
		end
	end

	local problem = session._failure
	session._failure = nil
	-- A story in the middle of a line cannot be rewound, so use a new one.
	build(session)
	session.story.state:LoadJson(session._checkpoint.state)
	session._lines = session._checkpoint.lines
	session.turn = nil
	session.status = "idle"
	return "failed", problem
end

-- Completes the current turn without waiting for the next frame.
function Session.finish(session: Session)
	while session.status == "running" and not session.stepping do
		Session.step(session, 50)
	end
end

-- The state to store. During a call from the story to the game, this is the
-- state before the turn.
function Session.save(session: Session): Saved
	if session.stepping then
		return session._checkpoint
	end
	Session.finish(session)
	return {
		state = session.story.state:ToJson(),
		lines = if #session.story.currentChoices > 0 then session._lines else {},
	}
end

-- A disconnect never runs outstanding story code to produce a save.
function Session.checkpoint(session: Session): Saved
	return if session.status == "running" then session._checkpoint else Session.save(session)
end

-- Raises an error and changes nothing if the save does not fit the story.
function Session.load(session: Session, saved: Saved)
	if type(saved) ~= "table" or type(saved.state) ~= "string" or type(saved.lines) ~= "table" then
		error("Not a saved ink session", 0)
	end
	session.story.state:LoadJson(saved.state)
	session._lines = saved.lines
end

local function begin(session: Session)
	session._spent = 0
	session._stopping = false
	session._failure = nil
	session.turn = nil
	session.status = "running"
end

-- Starts at a knot or stitch. Without a path, goes on where the story was,
-- which shows the last turn again if it ended with choices. Returns false if
-- the story is busy or has nothing left to show.
function Session.start(session: Session, path: string?, ...: any): boolean
	if session._stopping then
		Session.finish(session)
	end
	if session.status == "running" then
		return false
	end
	local story = session.story
	local checkpoint = Session.save(session)
	if path then
		local ok, problem = pcall(story.ChoosePathString, story, path, true, ...)
		if not ok then
			story.state:LoadJson(checkpoint.state)
			session.status = "idle"
			error(problem, 0)
		end
		session._lines = {}
	elseif story.canContinue then
		session._lines = {}
	elseif #story.currentChoices == 0 then
		return false
	end
	session._checkpoint = checkpoint
	begin(session)
	return true
end

-- Both values can come from a client. Accepts only a choice of the turn that is
-- waiting, so a repeated or late request has no effect.
function Session.choose(session: Session, turn: unknown, index: unknown): boolean
	local current = session.turn
	if
		session.status ~= "waiting"
		or not current
		or turn ~= current.id
		or type(index) ~= "number"
		or not current.choices[index]
	then
		return false
	end
	session._checkpoint = Session.save(session)
	session.story:ChooseChoiceIndex(index)
	session._lines = {}
	begin(session)
	return true
end

-- Ends the conversation. A running turn stops after its current line. Returns
-- whether the conversation is over already.
function Session.stop(session: Session): boolean
	if session.status == "running" then
		session._stopping = true
		return false
	end
	session.status = "idle"
	return true
end

return Session
