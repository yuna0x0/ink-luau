--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Everything that changes while a story is played: variables, read counts, the
-- current position, the call stack and the output. This is what is saved.

local CallStack = require("./CallStack")
local HostValues = require("./HostValues")
local Objects = require("./Objects")
local OrderedMap = require("./OrderedMap")
local Path = require("./Path")
local Serialisation = require("./Serialisation")
local SimpleJson = require("./SimpleJson")
local StatePatch = require("./StatePatch")
local VariablesState = require("./VariablesState")
local class = require("./class")

type Object = Objects.Object
type Container = Objects.Container
type Pointer = Objects.Pointer
type CountMap = OrderedMap.OrderedMap<string, number>

local PushPopType = Objects.PushPopType
local NULL_POINTER = Objects.NULL_POINTER

local SAVE_VERSION = 10
local MIN_COMPATIBLE_SAVE_VERSION = 8
local STORY_FORMAT_VERSION = 21
local DEFAULT_FLOW_NAME = "DEFAULT_FLOW"

-- A choice offered to the player.
export type Choice = {
	text: string,
	-- The position of the choice in `story.currentChoices`, for
	-- `story:ChooseChoiceIndex`.
	index: number,
	-- The tags written in the choice, nil when there are none.
	tags: { string }?,
	-- Where in the story the choice was written.
	sourcePath: string,
	-- Always false for the choices in `story.currentChoices`.
	isInvisibleDefault: boolean,
	-- The content that follows the choice.
	targetPath: Path.Path,
	threadAtGeneration: CallStack.Thread?,
	originalThreadIndex: number,
}

type Flow = {
	name: string,
	callStack: CallStack.CallStack,
	outputStream: { Object },
	currentChoices: { Choice },
}

-- The parts of a story that its state uses.
export type StoryContext = CallStack.StoryContext & {
	listDefinitions: VariablesState.ListDefinitions,
	throwStoryError: (self: any, message: string) -> never,
}

export type StoryState = {
	-- Computed properties
	read currentText: string,
	read currentTags: { string },
	read currentPathString: string?,
	read previousPathString: string?,
	read currentFlowName: string,
	read currentFlowIsDefaultFlow: boolean,
	read aliveFlowNames: { string },
	read callstackDepth: number,

	ToJson: (self: StoryState) -> string,
	LoadJson: (self: StoryState, json: string) -> (),
	VisitCountAtPathString: (self: StoryState, path: string) -> number,
	ForceEnd: (self: StoryState) -> (),

	-- `LoadJson` has loaded a state.
	onDidLoadState: (() -> ())?,
	-- Starts at -1, and goes up with each choice and each `ChoosePathString`.
	currentTurnIndex: number,
	-- The seed of RANDOM and shuffles. Set it for repeatable results.
	storySeed: number,
	-- The last random number, which is part of the next one
	previousRandom: number,
	-- Whether the content ended with `-> DONE` or `-> END`
	didSafeExit: boolean,
	-- See `Story.currentErrors`.
	currentErrors: { string }?,
	-- See `Story.currentWarnings`.
	currentWarnings: { string }?,
	evaluationStack: { Object },
	divertedPointer: Pointer,
	variables: VariablesState.VariablesState,

	_story: StoryContext,
	_currentFlow: Flow,
	_namedFlows: OrderedMap.OrderedMap<string, Flow>?,
	_visitCounts: CountMap,
	_turnIndices: CountMap,
	_patch: StatePatch.StatePatch?,
	_text: string?,
	_tags: { string }?,
}

local StoryState = {}

local methods = {}
local getters = {}
local metatable = class("StoryState", methods, getters)

-- Creation -----------------------------------------------------------------

local function newFlow(name: string, story: StoryContext): Flow
	return {
		name = name,
		callStack = CallStack.new(story.mainContentContainer),
		outputStream = {},
		currentChoices = {},
	}
end

function StoryState.new(story: StoryContext): StoryState
	local flow = newFlow(DEFAULT_FLOW_NAME, story)
	local state = {
		currentTurnIndex = -1,
		storySeed = math.random(0, 99),
		previousRandom = 0,
		didSafeExit = false,
		evaluationStack = {},
		divertedPointer = NULL_POINTER,
		variables = VariablesState.new(flow.callStack, story.listDefinitions, function(message)
			return story:throwStoryError(message)
		end),
		_story = story,
		_currentFlow = flow,
		_visitCounts = OrderedMap.new(),
		_turnIndices = OrderedMap.new(),
	}
	return setmetatable(state, metatable) :: any
end

-- A copy whose changes are kept in a patch, until `applyAnyPatch` or
-- `restoreAfterPatch`. Story objects are shared, because they are not changed
-- after they are created.
function StoryState.copyAndStartPatching(self: StoryState, forBackgroundSave: boolean): StoryState
	local flow = self._currentFlow
	local choices: { Choice } = table.clone(flow.currentChoices)
	if forBackgroundSave then
		-- The threads of the choices can change while the save is in progress.
		for i, choice in choices do
			local copy = table.clone(choice)
			if choice.threadAtGeneration then
				copy.threadAtGeneration = CallStack.copyThread(choice.threadAtGeneration)
			end
			choices[i] = copy
		end
	end

	local newCurrentFlow: Flow = {
		name = flow.name,
		callStack = CallStack.copy(flow.callStack),
		outputStream = table.clone(flow.outputStream),
		currentChoices = choices,
	}
	local namedFlows = self._namedFlows
	if namedFlows then
		namedFlows = OrderedMap.copy(namedFlows)
		OrderedMap.set(namedFlows :: any, flow.name, newCurrentFlow)
	end

	local patch = StatePatch.new(self._patch)
	local copy: StoryState = setmetatable({
		currentTurnIndex = self.currentTurnIndex,
		storySeed = self.storySeed,
		previousRandom = self.previousRandom,
		didSafeExit = self.didSafeExit,
		currentErrors = if self.currentErrors then table.clone(self.currentErrors) else nil,
		currentWarnings = if self.currentWarnings then table.clone(self.currentWarnings) else nil,
		evaluationStack = table.clone(self.evaluationStack),
		divertedPointer = self.divertedPointer,
		onDidLoadState = self.onDidLoadState,
		variables = self.variables,
		_story = self._story,
		_currentFlow = newCurrentFlow,
		_namedFlows = namedFlows,
		-- Only read while there is a patch
		_visitCounts = self._visitCounts,
		_turnIndices = self._turnIndices,
		_patch = patch,
	}, metatable) :: any

	copy.variables.callStack = newCurrentFlow.callStack
	copy.variables.patch = patch
	return copy
end

-- Takes the variables back from a patched copy of this state.
function StoryState.restoreAfterPatch(self: StoryState)
	self.variables.callStack = self._currentFlow.callStack
	self.variables.patch = self._patch
end

function StoryState.applyAnyPatch(self: StoryState)
	local patch = self._patch
	if patch == nil then
		return
	end
	VariablesState.applyPatch(self.variables)
	for _, container in patch.visitCounts.keys do
		local path = Objects.path(container).componentsString
		OrderedMap.set(self._visitCounts, path, patch.visitCounts.values[container])
	end
	for _, container in patch.turnIndices.keys do
		local path = Objects.path(container).componentsString
		OrderedMap.set(self._turnIndices, path, patch.turnIndices.values[container])
	end
	self._patch = nil
end

-- Simple access ------------------------------------------------------------

function StoryState.callStack(self: StoryState): CallStack.CallStack
	return self._currentFlow.callStack
end

function StoryState.outputStream(self: StoryState): { Object }
	return self._currentFlow.outputStream
end

-- The choices that have been generated so far.
function StoryState.generatedChoices(self: StoryState): { Choice }
	return self._currentFlow.currentChoices
end

function StoryState.currentPointer(self: StoryState): Pointer
	return CallStack.currentElement(self._currentFlow.callStack).currentPointer
end

function StoryState.setCurrentPointer(self: StoryState, pointer: Pointer)
	CallStack.currentElement(self._currentFlow.callStack).currentPointer = pointer
end

function StoryState.previousPointer(self: StoryState): Pointer
	return CallStack.currentThread(self._currentFlow.callStack).previousPointer
end

function StoryState.setPreviousPointer(self: StoryState, pointer: Pointer)
	CallStack.currentThread(self._currentFlow.callStack).previousPointer = pointer
end

function StoryState.inExpressionEvaluation(self: StoryState): boolean
	return CallStack.currentElement(self._currentFlow.callStack).inExpressionEvaluation
end

function StoryState.setInExpressionEvaluation(self: StoryState, value: boolean)
	CallStack.currentElement(self._currentFlow.callStack).inExpressionEvaluation = value
end

function StoryState.hasError(self: StoryState): boolean
	return self.currentErrors ~= nil and #self.currentErrors > 0
end

function StoryState.hasWarning(self: StoryState): boolean
	return self.currentWarnings ~= nil and #self.currentWarnings > 0
end

function StoryState.canContinue(self: StoryState): boolean
	return StoryState.currentPointer(self).container ~= nil and not StoryState.hasError(self)
end

function StoryState.addError(self: StoryState, message: string, isWarning: boolean)
	local list = (if isWarning then self.currentWarnings else self.currentErrors) or {}
	table.insert(list, message)
	if isWarning then
		self.currentWarnings = list
	else
		self.currentErrors = list
	end
end

function StoryState.resetErrors(self: StoryState)
	self.currentErrors = nil
	self.currentWarnings = nil
end

-- Visit counts -------------------------------------------------------------

-- How often a knot or stitch was visited, by its path ("knot.stitch"). The
-- compiler records this only for places that the story asks for, unless
-- `countAllVisits` is set.
function methods.VisitCountAtPathString(self: StoryState, pathString: string): number
	local patch = self._patch
	if patch then
		local container = self._story:contentAtPath(Path.parse(pathString))
		if container.kind ~= "Container" then
			error(`Content at path not found: {pathString}`, 2)
		end
		local count = patch.visitCounts.values[container]
		if count then
			return count
		end
	end
	return self._visitCounts.values[pathString] or 0
end

function StoryState.visitCount(self: StoryState, container: Container): number
	if not container.visitsShouldBeCounted then
		return self._story:throwStoryError(
			`Read count for target ({container.name or ""} - on ) unknown.`
		)
	end
	local patch = self._patch
	local patched = if patch then patch.visitCounts.values[container] else nil
	return patched or self._visitCounts.values[Objects.path(container).componentsString] or 0
end

function StoryState.incrementVisitCount(self: StoryState, container: Container)
	local count = StoryState.visitCount(self, container) + 1
	if self._patch then
		OrderedMap.set(self._patch.visitCounts, container, count)
	else
		OrderedMap.set(self._visitCounts, Objects.path(container).componentsString, count)
	end
end

function StoryState.recordTurnIndex(self: StoryState, container: Container)
	if self._patch then
		OrderedMap.set(self._patch.turnIndices, container, self.currentTurnIndex)
	else
		local path = Objects.path(container).componentsString
		OrderedMap.set(self._turnIndices, path, self.currentTurnIndex)
	end
end

-- The number of turns since a container was visited, or -1 if it never was.
function StoryState.turnsSince(self: StoryState, container: Container): number
	if not container.turnIndexShouldBeCounted then
		return self._story:throwStoryError(
			`TURNS_SINCE() for target ({container.name or ""} - on ) unknown.`
		)
	end
	local patch = self._patch
	local index = (if patch then patch.turnIndices.values[container] else nil)
		or self._turnIndices.values[Objects.path(container).componentsString]
	return if index then self.currentTurnIndex - index else -1
end

-- Output -------------------------------------------------------------------

local function outputChanged(self: StoryState)
	self._text = nil
	self._tags = nil
end

function StoryState.resetOutput(self: StoryState, objects: { Object }?)
	self._currentFlow.outputStream = if objects then table.clone(objects) else {}
	outputChanged(self)
end

-- Removes spaces and tabs from the start and the end of every line, and turns
-- other runs of them into one space.
function StoryState.cleanWhitespace(text: string): string
	text = string.gsub(text, "[ \t]+", " ")
	text = string.gsub(text, " \n", "\n")
	text = string.gsub(text, "\n ", "\n")
	return string.match(text, "^ ?(.-) ?$") :: string
end

-- See `Story.currentText`.
function getters.currentText(self: StoryState): string
	local cached = self._text
	if cached then
		return cached
	end
	local parts: { string } = {}
	local inTag = false
	for _, object in self._currentFlow.outputStream do
		if object.kind == "String" then
			if not inTag then
				table.insert(parts, object.value)
			end
		elseif object.kind == "ControlCommand" then
			if object.command == "BeginTag" then
				inTag = true
			elseif object.command == "EndTag" then
				inTag = false
			end
		end
	end
	local text = StoryState.cleanWhitespace(table.concat(parts))
	self._text = text
	return text
end

-- See `Story.currentTags`.
function getters.currentTags(self: StoryState): { string }
	local cached = self._tags
	if cached then
		return cached
	end
	local tags: { string } = {}
	local tag = ""
	local inTag = false
	local function finishTag()
		if tag ~= "" then
			table.insert(tags, StoryState.cleanWhitespace(tag))
			tag = ""
		end
	end
	for _, object in self._currentFlow.outputStream do
		if object.kind == "ControlCommand" then
			if object.command == "BeginTag" then
				if inTag then
					finishTag()
				end
				inTag = true
			elseif object.command == "EndTag" then
				finishTag()
				inTag = false
			end
		elseif inTag then
			if object.kind == "String" then
				tag ..= object.value
			end
		elseif object.kind == "Tag" and object.text ~= "" then
			table.insert(tags, object.text)
		end
	end
	finishTag()
	self._tags = tags
	return tags
end

function StoryState.outputEndsInNewline(self: StoryState): boolean
	local output = self._currentFlow.outputStream
	for i = #output, 1, -1 do
		local object = output[i]
		if object.kind == "ControlCommand" then
			return false
		elseif object.kind == "String" then
			if object.isNewline then
				return true
			elseif not object.isInlineWhitespace then
				return false
			end
		end
	end
	return false
end

local function outputContainsContent(self: StoryState): boolean
	for _, object in self._currentFlow.outputStream do
		if object.kind == "String" then
			return true
		end
	end
	return false
end

function StoryState.inStringEvaluation(self: StoryState): boolean
	local output = self._currentFlow.outputStream
	for i = #output, 1, -1 do
		local object = output[i]
		if object.kind == "ControlCommand" and object.command == "BeginString" then
			return true
		end
	end
	return false
end

-- Removes the newlines at the end of the output, and the whitespace after the
-- first of them.
local function trimNewlines(self: StoryState)
	local output = self._currentFlow.outputStream
	local removeFrom: number? = nil
	for i = #output, 1, -1 do
		local object = output[i]
		if object.kind == "ControlCommand" then
			break
		elseif object.kind == "String" then
			if object.isNewline then
				removeFrom = i
			elseif not object.isInlineWhitespace then
				break
			end
		end
	end
	if removeFrom then
		for i = #output, removeFrom, -1 do
			if output[i].kind == "String" then
				table.remove(output, i)
			end
		end
	end
	outputChanged(self)
end

local function removeExistingGlue(self: StoryState)
	local output = self._currentFlow.outputStream
	for i = #output, 1, -1 do
		local object = output[i]
		if object.kind == "Glue" then
			table.remove(output, i)
		elseif object.kind == "ControlCommand" then
			break
		end
	end
	outputChanged(self)
end

-- Whether text belongs in the output, or is whitespace that is dropped because
-- of glue, the start of a function, or a newline before it.
local function shouldIncludeText(self: StoryState, text: Objects.StringValue): boolean
	local output = self._currentFlow.outputStream
	local callStack = self._currentFlow.callStack

	-- These positions are counted from 0, and -1 stands for none.
	local functionTrimIndex = -1
	local element = CallStack.currentElement(callStack)
	if element.type == PushPopType.Function then
		functionTrimIndex = element.functionStartInOutputStream
	end

	local glueTrimIndex = -1
	for i = #output - 1, 0, -1 do
		local object = output[i + 1]
		if object.kind == "Glue" then
			glueTrimIndex = i
			break
		elseif object.kind == "ControlCommand" and object.command == "BeginString" then
			-- Text in a string is not trimmed beyond the start of that string.
			if i >= functionTrimIndex then
				functionTrimIndex = -1
			end
			break
		end
	end

	if glueTrimIndex ~= -1 or functionTrimIndex ~= -1 then
		if text.isNewline then
			return false
		elseif not text.isInlineWhitespace then
			if glueTrimIndex > -1 then
				removeExistingGlue(self)
			end
			-- The functions on the stack have now produced text, so whitespace at
			-- their start is no longer trimmed.
			if functionTrimIndex > -1 then
				local elements = CallStack.elements(callStack)
				for i = #elements, 1, -1 do
					if elements[i].type ~= PushPopType.Function then
						break
					end
					elements[i].functionStartInOutputStream = -1
				end
			end
		end
	elseif text.isNewline then
		return outputContainsContent(self) and not StoryState.outputEndsInNewline(self)
	end
	return true
end

local function pushIndividual(self: StoryState, object: Object)
	if object.kind == "Glue" then
		trimNewlines(self)
	elseif object.kind == "String" and not shouldIncludeText(self, object) then
		return
	end
	table.insert(self._currentFlow.outputStream, object)
	outputChanged(self)
end

-- Splits newlines at the start and the end off a text: "  \n \n a \n b \n "
-- becomes "  ", "\n", " a \n b ", "\n", " ". Several newlines become one.
-- Returns nil when there is nothing to split.
local function splitWhitespace(text: string): { string }?
	if not string.find(text, "\n", 1, true) then
		return nil
	end

	local headEnd = select(2, string.find(text, "^[ \t\n]*")) :: number
	local headFirst = string.find(text, "\n", 1, true) :: number?
	local headLast: number? = nil
	if headFirst and headFirst <= headEnd then
		headLast = headEnd
		while string.byte(text, headLast :: number) ~= 10 do
			headLast = headLast :: number - 1
		end
	else
		headFirst = nil
	end

	local tailStart = #text + 1
	while
		tailStart > 1 and string.find(string.sub(text, tailStart - 1, tailStart - 1), "[ \t\n]")
	do
		tailStart -= 1
	end
	local tailFirst = string.find(text, "\n", tailStart, true)
	local tailLast: number? = nil
	if tailFirst then
		tailLast = #text
		while string.byte(text, tailLast :: number) ~= 10 do
			tailLast = tailLast :: number - 1
		end
	end

	if headFirst == nil and tailLast == nil then
		return nil
	end

	local parts: { string } = {}
	local innerStart, innerEnd = 1, #text
	if headFirst and headLast then
		if headFirst > 1 then
			table.insert(parts, string.sub(text, 1, headFirst - 1))
		end
		table.insert(parts, "\n")
		innerStart = headLast + 1
	end
	if tailFirst then
		innerEnd = tailFirst - 1
	end
	if innerEnd >= innerStart then
		table.insert(parts, string.sub(text, innerStart, innerEnd))
	end
	if tailFirst and tailLast and tailFirst > (headLast or 0) then
		table.insert(parts, "\n")
		if tailLast < #text then
			table.insert(parts, string.sub(text, tailLast + 1))
		end
	end
	return parts
end
StoryState.splitWhitespace = splitWhitespace

function StoryState.pushToOutput(self: StoryState, object: Object)
	if object.kind == "String" then
		local parts = splitWhitespace(object.value)
		if parts then
			for _, part in parts do
				pushIndividual(self, Objects.newString(part))
			end
			return
		end
	end
	pushIndividual(self, object)
end

function StoryState.popFromOutput(self: StoryState, count: number)
	for _ = 1, count do
		table.remove(self._currentFlow.outputStream)
	end
	outputChanged(self)
end

-- Evaluation stack ---------------------------------------------------------

function StoryState.pushEvaluation(self: StoryState, object: Object)
	if object.kind == "List" then
		-- Looks up the LISTs that a list refers to, so that operations that need
		-- other items of them can find those.
		local list = object.value
		local originNames = list.originNames
		if originNames then
			local origins = {}
			for _, name in originNames do
				local definition = self._story.listDefinitions.definitions[name]
				if definition and not table.find(origins, definition) then
					table.insert(origins, definition)
				end
			end
			list.origins = origins
		end
	end
	table.insert(self.evaluationStack, object)
end

function StoryState.popEvaluation(self: StoryState): Object
	local object = table.remove(self.evaluationStack)
	if object == nil then
		error("The evaluation stack is empty", 0)
	end
	return object
end

function StoryState.popEvaluations(self: StoryState, count: number): { Object }
	local stack = self.evaluationStack
	if count > #stack then
		error("trying to pop too many objects", 0)
	end
	local popped = table.move(stack, #stack - count + 1, #stack, 1, {})
	for _ = 1, count do
		table.remove(stack)
	end
	return popped
end

-- Call stack ---------------------------------------------------------------

-- Ends the current flow without changing variables, like `-> END` in ink.
function methods.ForceEnd(self: StoryState)
	CallStack.reset(self._currentFlow.callStack)
	self._currentFlow.currentChoices = {}
	StoryState.setCurrentPointer(self, NULL_POINTER)
	StoryState.setPreviousPointer(self, NULL_POINTER)
	self.didSafeExit = true
end
StoryState.forceEnd = methods.ForceEnd

local function trimFunctionEnd(self: StoryState)
	local output = self._currentFlow.outputStream
	local element = CallStack.currentElement(self._currentFlow.callStack)
	local start = math.max(element.functionStartInOutputStream, 0)
	for i = #output, start + 1, -1 do
		local object = output[i]
		if object.kind == "String" then
			if not object.isNewline and not object.isInlineWhitespace then
				break
			end
			table.remove(output, i)
			outputChanged(self)
		end
	end
end

function StoryState.popCallStack(self: StoryState, elementType: Objects.PushPopType?)
	local callStack = self._currentFlow.callStack
	if CallStack.currentElement(callStack).type == PushPopType.Function then
		trimFunctionEnd(self)
	end
	CallStack.pop(callStack, elementType)
end

function StoryState.setChosenPath(self: StoryState, path: Path.Path, incrementingTurnIndex: boolean)
	self._currentFlow.currentChoices = {}
	local pointer = self._story:pointerAtPath(path)
	if pointer.container and pointer.index == -1 then
		pointer = Objects.startOf(pointer.container)
	end
	StoryState.setCurrentPointer(self, pointer)
	if incrementingTurnIndex then
		self.currentTurnIndex += 1
	end
end

-- Functions evaluated by the game ------------------------------------------

-- `arguments` is the result of table.pack.
function StoryState.pushArguments(self: StoryState, arguments: { [any]: any })
	for i = 1, arguments.n do
		local value = HostValues.fromHost(arguments[i])
		if value == nil or value.kind == "DivertTarget" then
			error(
				`ink arguments when calling EvaluateFunction / ChoosePathString must be a number, string, boolean or InkList. Argument was {typeof(
					arguments[i]
				)}`,
				0
			)
		end
		StoryState.pushEvaluation(self, value)
	end
end

function StoryState.startFunctionFromGame(
	self: StoryState,
	container: Container,
	arguments: { [any]: any }
)
	CallStack.push(
		self._currentFlow.callStack,
		PushPopType.FunctionEvaluationFromGame,
		#self.evaluationStack,
		0
	)
	StoryState.setCurrentPointer(self, Objects.startOf(container))
	StoryState.pushArguments(self, arguments)
end

function StoryState.tryExitFunctionFromGame(self: StoryState): boolean
	if CallStack.isEvaluatingFromGame(self._currentFlow.callStack) then
		StoryState.setCurrentPointer(self, NULL_POINTER)
		self.didSafeExit = true
		return true
	end
	return false
end

function StoryState.completeFunctionFromGame(self: StoryState): any
	local callStack = self._currentFlow.callStack
	local element = CallStack.currentElement(callStack)
	if element.type ~= PushPopType.FunctionEvaluationFromGame then
		error(
			`Expected external function evaluation to be complete. Stack trace: {CallStack.trace(
				callStack
			)}`,
			0
		)
	end

	-- The top of the stack is the return value. There can be more below it when
	-- too many arguments were passed.
	local returned: Object? = nil
	while #self.evaluationStack > element.evaluationStackHeightWhenPushed do
		local popped = StoryState.popEvaluation(self)
		returned = returned or popped
	end
	StoryState.popCallStack(self, PushPopType.FunctionEvaluationFromGame)

	if returned == nil or returned.kind == "Void" then
		return nil
	elseif returned.kind == "DivertTarget" then
		return returned.value.componentsString
	end
	return HostValues.toHost(returned :: Objects.Value)
end

-- Flows --------------------------------------------------------------------

function StoryState.switchFlow(self: StoryState, flowName: string)
	local flows = self._namedFlows
	if flows == nil then
		flows = OrderedMap.new() :: any
		OrderedMap.set(flows :: any, DEFAULT_FLOW_NAME, self._currentFlow)
		self._namedFlows = flows
	end
	if flowName == self._currentFlow.name then
		return
	end

	local flow = (flows :: any).values[flowName]
	if flow == nil then
		flow = newFlow(flowName, self._story)
		OrderedMap.set(flows :: any, flowName, flow)
	end
	self._currentFlow = flow
	self.variables.callStack = flow.callStack
	outputChanged(self)
end

function StoryState.switchToDefaultFlow(self: StoryState)
	if self._namedFlows then
		StoryState.switchFlow(self, DEFAULT_FLOW_NAME)
	end
end

function StoryState.removeFlow(self: StoryState, flowName: string)
	if flowName == DEFAULT_FLOW_NAME then
		error("Cannot destroy default flow", 3)
	end
	if self._currentFlow.name == flowName then
		StoryState.switchToDefaultFlow(self)
	end
	if self._namedFlows then
		OrderedMap.remove(self._namedFlows, flowName)
	end
end

-- See `Story.currentFlowName`.
function getters.currentFlowName(self: StoryState): string
	return self._currentFlow.name
end

-- See `Story.currentFlowIsDefaultFlow`.
function getters.currentFlowIsDefaultFlow(self: StoryState): boolean
	return self._currentFlow.name == DEFAULT_FLOW_NAME
end

-- Without the default flow
function getters.aliveFlowNames(self: StoryState): { string }
	local names = {}
	if self._namedFlows then
		for _, name in self._namedFlows.keys do
			if name ~= DEFAULT_FLOW_NAME then
				table.insert(names, name)
			end
		end
	end
	return names
end

-- Other properties ---------------------------------------------------------

-- How many tunnels and functions the story is in, counting its main content
function getters.callstackDepth(self: StoryState): number
	return #CallStack.elements(self._currentFlow.callStack)
end

-- The position in the story, or nil when there is no more content
function getters.currentPathString(self: StoryState): string?
	local path = Objects.pointerPath(StoryState.currentPointer(self))
	return if path then path.componentsString else nil
end

-- The position before the current one. After the end of the story, where it ended
function getters.previousPathString(self: StoryState): string?
	local path = Objects.pointerPath(StoryState.previousPointer(self))
	return if path then path.componentsString else nil
end

-- Saving -------------------------------------------------------------------

local function writeChoice(writer: SimpleJson.Writer, choice: Choice)
	SimpleJson.objectStart(writer)
	SimpleJson.property(writer, "text")
	SimpleJson.writeString(writer, choice.text)
	SimpleJson.property(writer, "index")
	SimpleJson.writeInt(writer, choice.index - 1)
	SimpleJson.property(writer, "originalChoicePath")
	SimpleJson.writeString(writer, choice.sourcePath)
	SimpleJson.property(writer, "originalThreadIndex")
	SimpleJson.writeInt(writer, choice.originalThreadIndex)
	SimpleJson.property(writer, "targetPath")
	SimpleJson.writeString(writer, choice.targetPath.componentsString)
	if choice.tags and #choice.tags > 0 then
		SimpleJson.property(writer, "tags")
		SimpleJson.arrayStart(writer)
		for _, tag in choice.tags do
			SimpleJson.writeString(writer, tag)
		end
		SimpleJson.arrayEnd(writer)
	end
	SimpleJson.objectEnd(writer)
end

local function writeFlow(writer: SimpleJson.Writer, flow: Flow)
	SimpleJson.objectStart(writer)
	SimpleJson.property(writer, "callstack")
	CallStack.write(writer, flow.callStack)
	SimpleJson.property(writer, "outputStream")
	Serialisation.writeObjects(writer, flow.outputStream)

	-- The threads of choices that are not on the call stack any more
	local hasChoiceThreads = false
	for _, choice in flow.currentChoices do
		local thread = choice.threadAtGeneration :: CallStack.Thread
		choice.originalThreadIndex = thread.index
		if CallStack.threadWithIndex(flow.callStack, thread.index) == nil then
			if not hasChoiceThreads then
				hasChoiceThreads = true
				SimpleJson.property(writer, "choiceThreads")
				SimpleJson.objectStart(writer)
			end
			SimpleJson.property(writer, string.format("%d", thread.index))
			CallStack.writeThread(writer, thread)
		end
	end
	if hasChoiceThreads then
		SimpleJson.objectEnd(writer)
	end

	SimpleJson.property(writer, "currentChoices")
	SimpleJson.arrayStart(writer)
	for _, choice in flow.currentChoices do
		writeChoice(writer, choice)
	end
	SimpleJson.arrayEnd(writer)
	SimpleJson.objectEnd(writer)
end

-- The state as a string, in the format that the official runtime uses.
function methods.ToJson(self: StoryState): string
	local writer = SimpleJson.newWriter()
	SimpleJson.objectStart(writer)

	SimpleJson.property(writer, "flows")
	SimpleJson.objectStart(writer)
	local flows = self._namedFlows
	if flows then
		for _, name in flows.keys do
			SimpleJson.property(writer, name)
			writeFlow(writer, flows.values[name])
		end
	else
		SimpleJson.property(writer, self._currentFlow.name)
		writeFlow(writer, self._currentFlow)
	end
	SimpleJson.objectEnd(writer)

	SimpleJson.property(writer, "currentFlowName")
	SimpleJson.writeString(writer, self._currentFlow.name)
	SimpleJson.property(writer, "variablesState")
	VariablesState.write(writer, self.variables)
	SimpleJson.property(writer, "evalStack")
	Serialisation.writeObjects(writer, self.evaluationStack)

	local divertedPath = Objects.pointerPath(self.divertedPointer)
	if divertedPath then
		SimpleJson.property(writer, "currentDivertTarget")
		SimpleJson.writeString(writer, divertedPath.componentsString)
	end

	SimpleJson.property(writer, "visitCounts")
	Serialisation.writeIntMap(writer, self._visitCounts)
	SimpleJson.property(writer, "turnIndices")
	Serialisation.writeIntMap(writer, self._turnIndices)
	SimpleJson.property(writer, "turnIdx")
	SimpleJson.writeInt(writer, self.currentTurnIndex)
	SimpleJson.property(writer, "storySeed")
	SimpleJson.writeInt(writer, self.storySeed)
	SimpleJson.property(writer, "previousRandom")
	SimpleJson.writeInt(writer, self.previousRandom)
	SimpleJson.property(writer, "inkSaveVersion")
	SimpleJson.writeInt(writer, SAVE_VERSION)
	SimpleJson.property(writer, "inkFormatVersion")
	SimpleJson.writeInt(writer, STORY_FORMAT_VERSION)
	SimpleJson.objectEnd(writer)
	return SimpleJson.finish(writer)
end

-- Loading ------------------------------------------------------------------

local function readChoice(json: SimpleJson.JsonObject): Choice
	local values = SimpleJson.expect(json, "object", "currentChoices").values
	local tags = values["tags"]
	if tags ~= nil then
		for _, tag in SimpleJson.expect(tags, "array", "tags") do
			SimpleJson.expect(tag, "string", "tags")
		end
	end
	return {
		text = SimpleJson.expect(values["text"], "string", "text"),
		index = SimpleJson.expect(values["index"], "number", "index") + 1,
		tags = tags,
		sourcePath = SimpleJson.expect(
			values["originalChoicePath"],
			"string",
			"originalChoicePath"
		),
		isInvisibleDefault = false,
		targetPath = Path.parse(SimpleJson.expect(values["targetPath"], "string", "targetPath")),
		threadAtGeneration = nil,
		originalThreadIndex = SimpleJson.expect(
			values["originalThreadIndex"],
			"number",
			"originalThreadIndex"
		),
	}
end

-- `callStackKey` is different in saves from before there were flows.
local function readFlow(
	name: string,
	values: { [string]: any },
	callStackKey: string,
	story: StoryContext
): Flow
	local flow = newFlow(name, story)
	CallStack.load(flow.callStack, values[callStackKey], story)
	flow.outputStream = Serialisation.readObjects(values["outputStream"])
	for _, choiceJson in SimpleJson.expect(values["currentChoices"], "array", "currentChoices") do
		local choice = readChoice(choiceJson)
		local active = CallStack.threadWithIndex(flow.callStack, choice.originalThreadIndex)
		if active then
			choice.threadAtGeneration = CallStack.copyThread(active)
		else
			local saved =
				SimpleJson.expect(values["choiceThreads"], "object", "choiceThreads").values[string.format(
					"%d",
					choice.originalThreadIndex
				)]
			choice.threadAtGeneration =
				CallStack.loadThread(SimpleJson.expect(saved, "object", "choiceThreads"), story)
		end
		table.insert(flow.currentChoices, choice)
	end
	return flow
end

local function readIntMap(json: SimpleJson.JsonObject): CountMap
	for _, key in SimpleJson.expect(json, "object", "visitCounts").keys do
		SimpleJson.expect(json.values[key], "number", key)
	end
	return OrderedMap.copy(json)
end

type SavedState = {
	currentFlow: Flow,
	namedFlows: OrderedMap.OrderedMap<string, Flow>?,
	globals: VariablesState.Variables,
	evaluationStack: { Object },
	divertedPointer: Pointer,
	visitCounts: CountMap,
	turnIndices: CountMap,
	turnIndex: number,
	storySeed: number,
	previousRandom: number,
}

local function readState(self: StoryState, values: { [string]: any }): SavedState
	local story = self._story
	local currentFlow: Flow?
	local namedFlows: OrderedMap.OrderedMap<string, Flow>? = nil
	if values["flows"] ~= nil then
		local flowsJson = SimpleJson.expect(values["flows"], "object", "flows")
		local flows: OrderedMap.OrderedMap<string, Flow> = OrderedMap.new() :: any
		for _, name in flowsJson.keys do
			local flowJson = SimpleJson.expect(flowsJson.values[name], "object", "flow")
			OrderedMap.set(flows, name, readFlow(name, flowJson.values, "callstack", story))
		end
		if #flows.keys == 1 then
			currentFlow = flows.values[flows.keys[1]]
		else
			namedFlows = flows
			currentFlow = flows.values[SimpleJson.expect(
				values["currentFlowName"],
				"string",
				"currentFlowName"
			)]
		end
	else
		currentFlow = readFlow(DEFAULT_FLOW_NAME, values, "callstackThreads", story)
	end
	if currentFlow == nil then
		error("the current flow is missing", 0)
	end

	local divertedPath = values["currentDivertTarget"]
	return {
		currentFlow = currentFlow,
		namedFlows = namedFlows,
		globals = VariablesState.read(self.variables, values["variablesState"]),
		evaluationStack = Serialisation.readObjects(values["evalStack"]),
		divertedPointer = if divertedPath ~= nil
			then story:pointerAtPath(
				Path.parse(SimpleJson.expect(divertedPath, "string", "currentDivertTarget"))
			)
			else NULL_POINTER,
		visitCounts = readIntMap(values["visitCounts"]),
		turnIndices = readIntMap(values["turnIndices"]),
		turnIndex = SimpleJson.expect(values["turnIdx"], "number", "turnIdx"),
		storySeed = SimpleJson.expect(values["storySeed"], "number", "storySeed"),
		-- Missing from saves made by some versions of inkjs
		previousRandom = if values["previousRandom"] == nil
			then 0
			else SimpleJson.expect(values["previousRandom"], "number", "previousRandom"),
	}
end

-- Loads a state made by `ToJson`, or by another ink runtime. Everything is read
-- before anything is changed, so an invalid state causes an error and leaves
-- the current one as it is.
function methods.LoadJson(self: StoryState, json: string)
	local isJson, root: any = pcall(SimpleJson.parseObject, json)
	if not isJson then
		error(`ink save format incorrect, can't load: {root}`, 2)
	end
	local version = root.values["inkSaveVersion"]
	if type(version) ~= "number" then
		error("ink save format incorrect, can't load.", 2)
	elseif version < MIN_COMPATIBLE_SAVE_VERSION then
		error(
			`Ink save format isn't compatible with the current version (saw '{version}', but minimum is {MIN_COMPATIBLE_SAVE_VERSION}), so can't load.`,
			2
		)
	end

	local isValid, saved: any = pcall(readState, self, root.values)
	if not isValid then
		error(`ink save format incorrect, can't load: {saved}`, 2)
	end

	self._namedFlows = saved.namedFlows
	self._currentFlow = saved.currentFlow
	outputChanged(self)
	self.variables.globals = saved.globals
	self.variables.callStack = saved.currentFlow.callStack
	self.evaluationStack = saved.evaluationStack
	self.divertedPointer = saved.divertedPointer
	self._visitCounts = saved.visitCounts
	self._turnIndices = saved.turnIndices
	self.currentTurnIndex = saved.turnIndex
	self.storySeed = saved.storySeed
	self.previousRandom = saved.previousRandom

	if self.onDidLoadState then
		self.onDidLoadState()
	end
end

return StoryState
