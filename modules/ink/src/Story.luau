--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- A compiled story and the engine that runs it. The names of the API are those
-- of the official C# runtime, so ink's "Running Your Ink" applies to it.

local CallStack = require("./CallStack")
local HostValues = require("./HostValues")
local InkList = require("./InkList")
local ListDefinition = require("./ListDefinition")
local ListDefinitions = require("./ListDefinitions")
local NativeFunctions = require("./NativeFunctions")
local Numbers = require("./Numbers")
local Objects = require("./Objects")
local OrderedMap = require("./OrderedMap")
local Path = require("./Path")
local SeededRandom = require("./SeededRandom")
local Serialisation = require("./Serialisation")
local SimpleJson = require("./SimpleJson")
local StoryException = require("./StoryException")
local StoryState = require("./StoryState")
local Text = require("./Text")
local VariablesState = require("./VariablesState")
local class = require("./class")

type Object = Objects.Object
type Container = Objects.Container
type Pointer = Objects.Pointer
type StoryState = StoryState.StoryState

export type Choice = StoryState.Choice

-- "Error" stops the current flow of the story, and "Warning" does not.
export type ErrorType = "Error" | "Warning"
export type ErrorHandler = (message: string, errorType: ErrorType) -> ()
export type VariableObserver = (variableName: string, newValue: any) -> ()
export type ExternalFunction = (...any) -> any

type ExternalFunctionDefinition = {
	call: ExternalFunction,
	lookaheadSafe: boolean,
}

export type Story = {
	-- Computed properties
	read canContinue: boolean,
	read currentText: string,
	read currentTags: { string },
	read currentChoices: { Choice },
	read currentErrors: { string }?,
	read currentWarnings: { string }?,
	read hasError: boolean,
	read hasWarning: boolean,
	read currentFlowName: string,
	read currentFlowIsDefaultFlow: boolean,
	read aliveFlowNames: { string },
	read globalTags: { string }?,
	read variablesState: { [string]: any },
	read asyncContinueComplete: boolean,
	read mainContentContainer: Container,

	-- Event handlers, to be set by the game

	-- Gets the errors and warnings of the story. Without it, `Continue` raises
	-- an error for them.
	onError: ErrorHandler?,
	-- A line is complete, or `ContinueAsync` reached the end of one.
	onDidContinue: (() -> ())?,
	-- `ChooseChoiceIndex` is about to make a choice.
	onMakeChoice: ((choice: Choice) -> ())?,
	-- `EvaluateFunction` is about to call a function of the story.
	onEvaluateFunction: ((functionName: string, arguments: { any }) -> ())?,
	-- `EvaluateFunction` is done, with the printed text and the return value.
	onCompleteEvaluateFunction: ((
		functionName: string,
		arguments: { any },
		textOutput: string,
		result: any
	) -> ())?,
	-- `ChoosePathString` is about to move the story.
	onChoosePathString: ((path: string, arguments: { any }) -> ())?,

	-- Whether an EXTERNAL function that is not bound uses the ink function of
	-- the same name. Default: false.
	allowExternalFunctionFallbacks: boolean,
	-- The progress of the player, to save and load it
	state: StoryState,
	-- The LISTs declared in the story
	listDefinitions: ListDefinitions.ListDefinitions,

	Continue: (self: Story) -> string,
	ContinueMaximally: (self: Story) -> string,
	ContinueAsync: (self: Story, millisecondsLimit: number) -> (),
	ChooseChoiceIndex: (self: Story, index: number) -> (),
	ChoosePathString: (self: Story, path: string, resetCallstack: boolean?, ...any) -> (),
	EvaluateFunction: (self: Story, functionName: string, ...any) -> (any, string),
	HasFunction: (self: Story, functionName: string) -> boolean,
	BindExternalFunction: (
		self: Story,
		functionName: string,
		call: ExternalFunction,
		lookaheadSafe: boolean?
	) -> (),
	UnbindExternalFunction: (self: Story, functionName: string) -> (),
	ValidateExternalBindings: (self: Story) -> (),
	ObserveVariable: (self: Story, variableName: string, observer: VariableObserver) -> (),
	ObserveVariables: (self: Story, variableNames: { string }, observer: VariableObserver) -> (),
	RemoveVariableObserver: (self: Story, observer: VariableObserver?, variableName: string?) -> (),
	TagsForContentAtPath: (self: Story, path: string) -> { string }?,
	SwitchFlow: (self: Story, flowName: string) -> (),
	SwitchToDefaultFlow: (self: Story) -> (),
	RemoveFlow: (self: Story, flowName: string) -> (),
	ResetState: (self: Story) -> (),
	ResetCallstack: (self: Story) -> (),
	CopyStateForBackgroundThreadSave: (self: Story) -> StoryState,
	BackgroundSaveComplete: (self: Story) -> (),
	ToJson: (self: Story) -> string,
	BuildStringOfHierarchy: (self: Story) -> string,

	-- Used by the state
	contentAtPath: (self: any, path: Path.Path) -> (Object, boolean),
	pointerAtPath: (self: any, path: Path.Path) -> Pointer,
	addWarning: (self: any, message: string) -> (),
	throwStoryError: (self: any, message: string) -> never,

	_mainContentContainer: Container,
	_externals: { [string]: ExternalFunctionDefinition },
	_variableObservers: { [string]: { VariableObserver } },
	_hasValidatedExternals: boolean,
	_asyncContinueActive: boolean,
	_stateSnapshotAtLastNewline: StoryState?,
	_sawLookaheadUnsafeFunctionAfterNewline: boolean,
	_recursiveContinueCount: number,
	_asyncSaving: boolean,
}

local FORMAT_VERSION = 21
local MIN_COMPATIBLE_FORMAT_VERSION = 18

local PushPopType = Objects.PushPopType
local NULL_POINTER = Objects.NULL_POINTER

local methods = {}
local getters = {}
local metatable = class("Story", methods, getters)

-- Errors -------------------------------------------------------------------

-- An error in the ink. While the story is running it ends up in `onError`.
-- Outside of that it is thrown to the game, as a string like any other error.
function methods.throwStoryError(self: Story, message: string): never
	if self._recursiveContinueCount > 0 then
		return StoryException.throw(message)
	end
	error(message, 0)
end

local function sourceLocation(self: Story): Objects.SourceLocation?
	local stack = CallStack.elements(StoryState.callStack(self.state))
	for i = #stack, 1, -1 do
		local at = Objects.location(Objects.resolvePointer(stack[i].currentPointer))
		if at then
			return at
		end
	end
	local output = StoryState.outputStream(self.state)
	for i = #output, 1, -1 do
		local at = Objects.location(output[i])
		if at then
			return at
		end
	end
	return nil
end

local function addError(self: Story, message: string, isWarning: boolean)
	local errorType = if isWarning then "WARNING" else "ERROR"
	local path = Objects.pointerPath(StoryState.currentPointer(self.state))
	local at = sourceLocation(self)
	local location = if at
		then `'{at.file or ""}' line {at.line}: `
		elseif path then `({path}): `
		else ""
	StoryState.addError(self.state, `RUNTIME {errorType}: {location}{message}`, isWarning)

	-- Further errors would only be caused by this one.
	if not isWarning then
		StoryState.forceEnd(self.state)
	end
end

function methods.addWarning(self: Story, message: string)
	addError(self, message, true)
end

local function assertNotInAsync(self: Story, activity: string)
	if self._asyncContinueActive then
		error(
			`Can't {activity}. Story is in the middle of a ContinueAsync(). Make more ContinueAsync() calls or a single Continue() call beforehand.`,
			3
		)
	end
end

-- Creation -----------------------------------------------------------------

local Story = {}

function Story.fromContainer(container: Container, lists: ListDefinitions.ListDefinitions): Story
	local story: Story = setmetatable({
		allowExternalFunctionFallbacks = false,
		listDefinitions = lists,
		_mainContentContainer = container,
		_externals = {},
		_variableObservers = {},
		_hasValidatedExternals = false,
		_asyncContinueActive = false,
		_sawLookaheadUnsafeFunctionAfterNewline = false,
		_recursiveContinueCount = 0,
		_asyncSaving = false,
	}, metatable) :: any
	story:ResetState()
	return story
end

-- A story from the JSON of the ink compiler, of this one or the official one.
function Story.new(json: string): Story
	local root = SimpleJson.parseObject(json).values

	local version = root["inkVersion"]
	if type(version) ~= "number" then
		error("ink version number not found. Are you sure it's a valid .ink.json file?", 2)
	elseif version > FORMAT_VERSION then
		error(
			"Version of ink used to build story was newer than the current version of the engine",
			2
		)
	elseif version < MIN_COMPATIBLE_FORMAT_VERSION then
		error(
			"Version of ink used to build story is too old to be loaded by this version of the engine",
			2
		)
	end
	if not SimpleJson.isArray(root["root"]) then
		error("Root node for ink not found. Are you sure it's a valid .ink.json file?", 2)
	end

	local listDefinitions = root["listDefs"]
	return Story.fromContainer(
		Serialisation.readObject(root["root"]) :: Container,
		if listDefinitions then ListDefinitions.read(listDefinitions) else ListDefinitions.new({})
	)
end

-- The compiled story as JSON
function methods.ToJson(self: Story): string
	local writer = SimpleJson.newWriter()
	SimpleJson.objectStart(writer)
	SimpleJson.property(writer, "inkVersion")
	SimpleJson.writeInt(writer, FORMAT_VERSION)
	SimpleJson.property(writer, "root")
	Serialisation.writeContainer(writer, self._mainContentContainer)
	SimpleJson.property(writer, "listDefs")
	ListDefinitions.write(writer, self.listDefinitions)
	SimpleJson.objectEnd(writer)
	return SimpleJson.finish(writer)
end

-- Properties ---------------------------------------------------------------

-- The root of the compiled story, for tools that inspect it
function getters.mainContentContainer(self: Story): Container
	return self._mainContentContainer
end

-- Whether there is another line to get with `Continue`
function getters.canContinue(self: Story): boolean
	return StoryState.canContinue(self.state)
end

-- The line of text from the last `Continue`
function getters.currentText(self: Story): string
	assertNotInAsync(self, "call currentText since it's a work in progress")
	return self.state.currentText
end

-- The tags of the line from the last `Continue`, without the `#`
function getters.currentTags(self: Story): { string }
	assertNotInAsync(self, "call currentTags since it's a work in progress")
	return self.state.currentTags
end

-- The choices that the player has now. Empty while the story can continue.
function getters.currentChoices(self: Story): { Choice }
	local choices: { Choice } = {}
	if not StoryState.canContinue(self.state) then
		for _, choice in StoryState.generatedChoices(self.state) do
			if not choice.isInvisibleDefault then
				table.insert(choices, choice)
				choice.index = #choices
			end
		end
	end
	return choices
end

-- Errors that were not given to `onError`
function getters.currentErrors(self: Story): { string }?
	return self.state.currentErrors
end

-- Warnings that were not given to `onError`
function getters.currentWarnings(self: Story): { string }?
	return self.state.currentWarnings
end

-- Whether `currentErrors` has any
function getters.hasError(self: Story): boolean
	return StoryState.hasError(self.state)
end

-- Whether `currentWarnings` has any
function getters.hasWarning(self: Story): boolean
	return StoryState.hasWarning(self.state)
end

-- The name of the current flow, `DEFAULT_FLOW` at first
function getters.currentFlowName(self: Story): string
	return self.state.currentFlowName
end

-- Whether the story is in the flow that it started with
function getters.currentFlowIsDefaultFlow(self: Story): boolean
	return self.state.currentFlowIsDefaultFlow
end

-- The names of the flows in use, without the default flow
function getters.aliveFlowNames(self: Story): { string }
	return self.state.aliveFlowNames
end

-- The global variables: `story.variablesState.health = 10`
function getters.variablesState(self: Story): { [string]: any }
	return self.state.variables.proxy
end

-- False between two calls of `ContinueAsync` that work on the same line
function getters.asyncContinueComplete(self: Story): boolean
	return not self._asyncContinueActive
end

-- Content lookup -----------------------------------------------------------

function methods.contentAtPath(self: Story, path: Path.Path): (Object, boolean)
	return Objects.contentAtPath(self._mainContentContainer, path)
end

local function knotWithName(self: Story, name: string): Container?
	return self._mainContentContainer.namedContent.values[name]
end

function methods.pointerAtPath(self: Story, path: Path.Path): Pointer
	local length = #path.components
	if length == 0 then
		return NULL_POINTER
	end

	local index = -1
	local last = Path.last(path)
	if type(last) == "number" then
		index = last
		length -= 1
	end

	local root = self._mainContentContainer
	local object, isApproximate = Objects.contentAtPath(root, path, length)
	if rawequal(object, root) and length > 0 then
		self:throwStoryError(
			`Failed to find content at path '{path}', and no approximation of it was possible.`
		)
	elseif isApproximate then
		self:addWarning(
			`Failed to find content at path '{path}', so it was approximated to: '{Objects.path(
				object
			)}'.`
		)
	end
	return { container = if object.kind == "Container" then object else nil, index = index }
end

-- Visiting containers ------------------------------------------------------

local function visitContainer(self: Story, container: Container, atStart: boolean)
	if not container.countingAtStartOnly or atStart then
		if container.visitsShouldBeCounted then
			StoryState.incrementVisitCount(self.state, container)
		end
		if container.turnIndexShouldBeCounted then
			StoryState.recordTurnIndex(self.state, container)
		end
	end
end

-- Counts visits to the containers that were entered by a divert. The content at
-- the new position itself is counted when it is stepped into.
local function visitChangedContainers(self: Story)
	local pointer = StoryState.currentPointer(self.state)
	if pointer.container == nil or pointer.index == -1 then
		return
	end

	local previousContainers: { [Container]: boolean } = {}
	local previousPointer = StoryState.previousPointer(self.state)
	if previousPointer.container then
		local resolved = Objects.resolvePointer(previousPointer)
		local ancestor: Container? = if resolved and resolved.kind == "Container"
			then resolved
			else previousPointer.container
		while ancestor do
			previousContainers[ancestor] = true
			ancestor = ancestor.parent
		end
	end

	local child = Objects.resolvePointer(pointer)
	if child == nil then
		return
	end
	local ancestor = child.parent
	local allEnteredAtStart = true
	while ancestor and (not previousContainers[ancestor] or ancestor.countingAtStartOnly) do
		-- Only entering at the very first piece of content counts as the start.
		allEnteredAtStart = allEnteredAtStart and rawequal(ancestor.content[1], child)
		visitContainer(self, ancestor, allEnteredAtStart)
		child = ancestor
		ancestor = ancestor.parent
	end
end

local function choosePath(self: Story, path: Path.Path, incrementingTurnIndex: boolean)
	StoryState.setChosenPath(self.state, path, incrementingTurnIndex)
	visitChangedContainers(self)
end

-- Snapshots ----------------------------------------------------------------

-- After a newline the story runs on, to find out whether glue follows. The
-- state at the newline is kept, to return to when the line turns out to be
-- complete.
local function takeSnapshot(self: Story)
	self._stateSnapshotAtLastNewline = self.state
	self.state = StoryState.copyAndStartPatching(self.state, false)
end

local function restoreSnapshot(self: Story)
	local snapshot = self._stateSnapshotAtLastNewline :: StoryState
	StoryState.restoreAfterPatch(snapshot)
	self.state = snapshot
	self._stateSnapshotAtLastNewline = nil
	-- During a background save the changes stay in a patch.
	if not self._asyncSaving then
		StoryState.applyAnyPatch(snapshot)
	end
end

local function discardSnapshot(self: Story)
	if not self._asyncSaving then
		StoryState.applyAnyPatch(self.state)
	end
	self._stateSnapshotAtLastNewline = nil
end

-- External functions -------------------------------------------------------

local function callExternalFunction(self: Story, name: string, argumentCount: number)
	local state = self.state
	local definition = self._externals[name]

	if definition == nil then
		local fallback = knotWithName(self, name)
		if not self.allowExternalFunctionFallbacks then
			error(
				`Trying to call EXTERNAL function '{name}' which has not been bound (and ink fallbacks disabled).`,
				0
			)
		elseif fallback == nil then
			error(
				`Trying to call EXTERNAL function '{name}' which has not been bound, and fallback ink function could not be found.`,
				0
			)
		end
		CallStack.push(
			StoryState.callStack(state),
			PushPopType.Function,
			0,
			#StoryState.outputStream(state)
		)
		state.divertedPointer = Objects.startOf(fallback)
		return
	end

	if not definition.lookaheadSafe then
		if StoryState.inStringEvaluation(state) then
			self:throwStoryError(
				`External function {name} could not be called because 1) it wasn't marked as lookaheadSafe when BindExternalFunction was called and 2) the story is in the middle of string generation, either because choice text is being generated, or because you have ink like "hello \{func()}". You can work around this by generating the result of your function into a temporary variable before the string or choice gets generated: ~ temp x = {name}()`
			)
		elseif self._stateSnapshotAtLastNewline ~= nil then
			-- The line before this is complete. Return to its end without calling
			-- the function; it is called when the story gets here again.
			self._sawLookaheadUnsafeFunctionAfterNewline = true
			return
		end
	end

	local arguments = {}
	for i, argument in StoryState.popEvaluations(state, argumentCount) do
		if not Objects.isValue(argument) then
			error(`Argument {i} of external function '{name}' has no value`, 0)
		end
		arguments[i] = HostValues.toHost(argument :: any)
	end

	local result = definition.call(table.unpack(arguments, 1, argumentCount))

	local returned: Object = Objects.newVoid()
	if result ~= nil then
		local value = HostValues.fromHost(result)
		if value == nil then
			error(`Could not create ink value from returned object of type {typeof(result)}`, 0)
		end
		returned = value
	end
	-- The function may have used the story, which replaces its state.
	StoryState.pushEvaluation(self.state, returned)
end

-- Control commands ---------------------------------------------------------

type Command = (self: Story, state: StoryState, command: Objects.ControlCommand) -> ()

local function assertEvaluating(state: StoryState, expected: boolean, message: string)
	if StoryState.inExpressionEvaluation(state) ~= expected then
		error(message, 0)
	end
end

-- Takes the output since the last command of the given name, and returns the
-- text in it. Tags in between are put back when `keepTags` is set.
local function takeOutputSince(
	self: Story,
	state: StoryState,
	commandName: string,
	keepTags: boolean
): string
	local output = StoryState.outputStream(state)
	local texts: { string } = {}
	local tags: { Object } = {}
	local consumed = 0
	for i = #output, 1, -1 do
		local object = output[i]
		consumed += 1
		if object.kind == "ControlCommand" then
			if object.command == commandName then
				break
			elseif not keepTags then
				self:throwStoryError("Unexpected ControlCommand while extracting tag from choice")
			end
		elseif object.kind == "String" then
			table.insert(texts, 1, object.value)
		elseif object.kind == "Tag" then
			table.insert(tags, 1, object)
		end
	end
	StoryState.popFromOutput(state, consumed)
	if keepTags then
		for _, tag in tags do
			StoryState.pushToOutput(state, tag)
		end
	end
	return table.concat(texts)
end

local function popFromStack(self: Story, state: StoryState, popType: Objects.PushPopType)
	-- `->-> target` returns from a tunnel and then goes somewhere else.
	local override: Path.Path? = nil
	if popType == PushPopType.Tunnel then
		local popped = StoryState.popEvaluation(state)
		if popped.kind == "DivertTarget" then
			override = popped.value
		elseif popped.kind ~= "Void" then
			error("Expected void if ->-> doesn't override target", 0)
		end
	end

	if StoryState.tryExitFunctionFromGame(state) then
		return
	end

	local callStack = StoryState.callStack(state)
	local currentType = CallStack.currentElement(callStack).type
	local canPop = CallStack.canPop(callStack)
	if currentType ~= popType or not canPop then
		local names = {
			[PushPopType.Function] = "function return statement (~ return)",
			[PushPopType.Tunnel] = "tunnel onwards statement (->->)",
		}
		local expected = if canPop then names[currentType] else "end of flow (-> END or choice)"
		self:throwStoryError(`Found {names[popType]}, when expected {expected}`)
	end

	StoryState.popCallStack(state)
	if override then
		state.divertedPointer = self:pointerAtPath(override)
	end
end

local function countForTarget(self: Story, state: StoryState, isTurnsSince: boolean, name: string)
	local target = StoryState.popEvaluation(state)
	if target.kind ~= "DivertTarget" then
		local note = if target.kind == "Int"
			then ". Did you accidentally pass a read count ('knot_name') instead of a target ('-> knot_name')?"
			else ""
		self:throwStoryError(
			`TURNS_SINCE expected a divert target (knot, stitch, label name), but saw {Objects.describe(
				target
			)}{note}`
		)
		return
	end

	local container, isApproximate = self:contentAtPath(target.value)
	local count: number
	if container.kind == "Container" and not isApproximate then
		count = if isTurnsSince
			then StoryState.turnsSince(state, container)
			else StoryState.visitCount(state, container)
	else
		count = if isTurnsSince then -1 else 0
		self:addWarning(`Failed to find container for {name} lookup at {target.value}`)
	end
	StoryState.pushEvaluation(state, Objects.newInt(count))
end

-- ink keeps the last result instead of the generator.
local function nextRandom(state: StoryState): number
	local generator = SeededRandom.new(Numbers.toInt(state.storySeed + state.previousRandom))
	return generator:next()
end

-- The next element of a shuffle. The order is worked out again every time, from
-- the place of the sequence in the story, the number of times it was completed
-- and the seed.
local function nextShuffleIndex(self: Story, state: StoryState): number
	local elementCount = StoryState.popEvaluation(state)
	if elementCount.kind ~= "Int" then
		self:throwStoryError("expected number of elements in sequence for shuffle index")
		return 0
	end
	local visitCount = StoryState.popEvaluation(state) :: Objects.IntValue
	local loopIndex = Numbers.divideInts(visitCount.value, elementCount.value)
	local iterationIndex = Numbers.remainderInts(visitCount.value, elementCount.value)

	local container = StoryState.currentPointer(state).container :: Container
	local pathSum = Text.utf16Sum(Objects.path(container).componentsString)
	local generator = SeededRandom.new(Numbers.toInt(pathSum + loopIndex + state.storySeed))

	local unpicked: { number } = {}
	for i = 0, elementCount.value - 1 do
		table.insert(unpicked, i)
	end
	for _ = 1, iterationIndex do
		table.remove(unpicked, generator:next() % #unpicked + 1)
	end
	return unpicked[generator:next() % #unpicked + 1]
end

local COMMANDS: { [string]: Command } = {
	EvalStart = function(_, state)
		assertEvaluating(state, false, "Already in expression evaluation?")
		StoryState.setInExpressionEvaluation(state, true)
	end,

	EvalEnd = function(_, state)
		assertEvaluating(state, true, "Not in expression evaluation mode")
		StoryState.setInExpressionEvaluation(state, false)
	end,

	EvalOutput = function(_, state)
		if #state.evaluationStack > 0 then
			local output = StoryState.popEvaluation(state)
			if output.kind ~= "Void" then
				local text = Objects.describe(output)
				StoryState.pushToOutput(state, Objects.newString(text))
			end
		end
	end,

	NoOp = function() end,

	Duplicate = function(_, state)
		StoryState.pushEvaluation(state, state.evaluationStack[#state.evaluationStack])
	end,

	PopEvaluatedValue = function(_, state)
		StoryState.popEvaluation(state)
	end,

	PopFunction = function(self, state)
		popFromStack(self, state, PushPopType.Function)
	end,

	PopTunnel = function(self, state)
		popFromStack(self, state, PushPopType.Tunnel)
	end,

	BeginString = function(_, state, command)
		StoryState.pushToOutput(state, command)
		assertEvaluating(state, true, "Expected to be in an expression when evaluating a string")
		StoryState.setInExpressionEvaluation(state, false)
	end,

	EndString = function(self, state)
		local text = takeOutputSince(self, state, "BeginString", true)
		StoryState.setInExpressionEvaluation(state, true)
		StoryState.pushEvaluation(state, Objects.newString(text))
	end,

	BeginTag = function(_, state, command)
		StoryState.pushToOutput(state, command)
	end,

	EndTag = function(self, state, command)
		if StoryState.inStringEvaluation(state) then
			-- A tag in the text of a choice: it is kept on the evaluation stack
			-- for the choice point that follows.
			local text = takeOutputSince(self, state, "BeginTag", false)
			local tag = Objects.newTag(StoryState.cleanWhitespace(text))
			StoryState.pushEvaluation(state, tag)
		else
			StoryState.pushToOutput(state, command)
		end
	end,

	ChoiceCount = function(_, state)
		StoryState.pushEvaluation(state, Objects.newInt(#StoryState.generatedChoices(state)))
	end,

	Turns = function(_, state)
		StoryState.pushEvaluation(state, Objects.newInt(state.currentTurnIndex + 1))
	end,

	TurnsSince = function(self, state)
		countForTarget(self, state, true, "TurnsSince")
	end,

	ReadCount = function(self, state)
		countForTarget(self, state, false, "ReadCount")
	end,

	Random = function(self, state)
		local max = StoryState.popEvaluation(state)
		local min = StoryState.popEvaluation(state)
		if min.kind ~= "Int" then
			self:throwStoryError("Invalid value for minimum parameter of RANDOM(min, max)")
			return
		end
		if max.kind ~= "Int" then
			self:throwStoryError("Invalid value for maximum parameter of RANDOM(min, max)")
			return
		end

		local difference = max.value - min.value
		local range = difference + 1
		if
			difference > Numbers.MAX_INT
			or difference < Numbers.MIN_INT
			or range > Numbers.MAX_INT
		then
			self:throwStoryError(
				"RANDOM was called with a range that exceeds the size that ink numbers can use."
			)
		elseif range <= 0 then
			self:throwStoryError(
				`RANDOM was called with minimum as {min.value} and maximum as {max.value}. The maximum must be larger`
			)
		end

		local result = nextRandom(state)
		state.previousRandom = result
		StoryState.pushEvaluation(state, Objects.newInt(result % range + min.value))
	end,

	SeedRandom = function(self, state)
		local seed = StoryState.popEvaluation(state)
		if seed.kind ~= "Int" then
			self:throwStoryError("Invalid value passed to SEED_RANDOM")
			return
		end
		state.storySeed = seed.value
		state.previousRandom = 0
		StoryState.pushEvaluation(state, Objects.newVoid())
	end,

	VisitIndex = function(_, state)
		local container = StoryState.currentPointer(state).container :: Container
		local count = StoryState.visitCount(state, container)
		StoryState.pushEvaluation(state, Objects.newInt(count - 1))
	end,

	SequenceShuffleIndex = function(self, state)
		StoryState.pushEvaluation(state, Objects.newInt(nextShuffleIndex(self, state)))
	end,

	-- The thread is started by `step`, after it has moved on.
	StartThread = function() end,

	Done = function(_, state)
		local callStack = StoryState.callStack(state)
		if CallStack.canPopThread(callStack) then
			CallStack.popThread(callStack)
		else
			state.didSafeExit = true
			StoryState.setCurrentPointer(state, NULL_POINTER)
		end
	end,

	End = function(_, state)
		StoryState.forceEnd(state)
	end,

	ListFromInt = function(self, state)
		local value = StoryState.popEvaluation(state)
		local listName = StoryState.popEvaluation(state)
		if value.kind ~= "Int" then
			StoryException.throw(
				"Passed non-integer when creating a list element from a numerical value."
			)
			return
		end
		local name = (listName :: Objects.StringValue).value
		local definition = self.listDefinitions.definitions[name]
		if definition == nil then
			StoryException.throw(`Failed to find LIST called {name}`)
		end
		local item = ListDefinition.itemWithValue(definition, value.value)
		StoryState.pushEvaluation(state, Objects.newListFromItem(item))
	end,

	ListRange = function(_, state)
		local max = StoryState.popEvaluation(state)
		local min = StoryState.popEvaluation(state)
		local list = StoryState.popEvaluation(state)
		if list.kind ~= "List" or not Objects.isValue(min) or not Objects.isValue(max) then
			StoryException.throw("Expected list, minimum and maximum for LIST_RANGE")
			return
		end
		-- Only integers and lists are bounds. Anything else has no effect.
		local function bound(object: Object): any
			return if object.kind == "Int" or object.kind == "List" then object.value else nil
		end
		local result = list.value:ListWithSubRange(bound(min), bound(max))
		StoryState.pushEvaluation(state, Objects.newList(result))
	end,

	ListRandom = function(self, state)
		local list = StoryState.popEvaluation(state)
		if list.kind ~= "List" then
			StoryException.throw("Expected list for LIST_RANDOM")
			return
		end
		local result = InkList.new()
		if list.value.Count > 0 then
			local random = nextRandom(state)
			local items = list.value._items
			local item = items.values[items.keys[random % #items.keys + 1]]
			result = InkList.new(item.originName, self)
			InkList.insert(result, item)
			state.previousRandom = random
		end
		StoryState.pushEvaluation(state, Objects.newList(result))
	end,
}

-- Stepping -----------------------------------------------------------------

local function isTruthy(self: Story, object: Object): boolean
	if object.kind == "DivertTarget" then
		self:throwStoryError(
			`Shouldn't use a divert target (to {object.value}) as a conditional value. Did you intend a function call 'likeThis()' or a read count check 'likeThis'? (no arrows)`
		)
	end
	return Objects.isValue(object) and Objects.isTruthy(object :: any)
end

local function performDivert(self: Story, state: StoryState, divert: Objects.Divert)
	if divert.isConditional and not isTruthy(self, StoryState.popEvaluation(state)) then
		return
	end

	local variableName = divert.variableDivertName
	if variableName then
		local contents = VariablesState.getVariable(state.variables, variableName)
		if contents == nil then
			self:throwStoryError(
				`Tried to divert using a target from a variable that could not be found ({variableName})`
			)
		elseif contents.kind ~= "DivertTarget" then
			local reason = if contents.kind == "Int" and contents.value == 0
				then "was empty/null (the value 0)."
				else `contained '{Objects.describe(contents)}'.`
			self:throwStoryError(
				`Tried to divert to a target from a variable, but the variable ({variableName}) didn't contain a divert target, it {reason}`
			)
		else
			state.divertedPointer = self:pointerAtPath(contents.value)
		end
	elseif divert.isExternal then
		callExternalFunction(
			self,
			Objects.divertTargetPathString(divert) :: string,
			divert.externalArgs
		)
		return
	else
		state.divertedPointer = Objects.divertTargetPointer(divert)
	end

	if divert.pushesToStack then
		CallStack.push(
			StoryState.callStack(state),
			divert.stackPushType,
			0,
			#StoryState.outputStream(state)
		)
	end
	if state.divertedPointer.container == nil then
		self:throwStoryError(`Divert resolution failed: {Objects.describe(divert)}`)
	end
end

-- Runs an object that controls the story. Returns false for ordinary content.
local function performLogic(self: Story, object: Object): boolean
	local state = self.state
	if object.kind == "Divert" then
		performDivert(self, state, object)
	elseif object.kind == "ControlCommand" then
		COMMANDS[object.command](self, state, object)
	elseif object.kind == "VariableAssignment" then
		-- This can be a void, from a function that did not return a value.
		local value = StoryState.popEvaluation(state)
		VariablesState.assign(state.variables, object, value)
	elseif object.kind == "VariableReference" then
		local value: Object?
		if object.pathForCount then
			local target = Objects.resolvePath(object, object.pathForCount)
			if target.kind == "Container" then
				value = Objects.newInt(StoryState.visitCount(state, target))
			end
		else
			value = VariablesState.getVariable(state.variables, object.name :: string)
		end
		if value == nil then
			self:addWarning(
				`Variable not found: '{object.name}'. Using default value of 0 (false). This can happen with temporary variables if the declaration hasn't yet been hit. Globals are always given a default value on load if a value doesn't exist in the save state.`
			)
			value = Objects.newInt(0)
		end
		StoryState.pushEvaluation(state, value :: Object)
	elseif object.kind == "NativeFunctionCall" then
		local count = NativeFunctions.parameterCount(object.name)
		local parameters = StoryState.popEvaluations(state, count)
		StoryState.pushEvaluation(state, NativeFunctions.call(object.name, parameters))
	else
		return false
	end
	return true
end

-- Takes the text of a choice, and the tags before it, off the evaluation stack.
local function popChoiceText(state: StoryState, tags: { string }): string
	local text = StoryState.popEvaluation(state) :: Objects.StringValue
	local stack = state.evaluationStack
	while #stack > 0 and stack[#stack].kind == "Tag" do
		table.insert(tags, 1, (StoryState.popEvaluation(state) :: Objects.Tag).text)
	end
	return text.value
end

local function processChoice(self: Story, choicePoint: Objects.ChoicePoint): Choice?
	local state = self.state
	local isShown = true
	if choicePoint.hasCondition and not isTruthy(self, StoryState.popEvaluation(state)) then
		isShown = false
	end

	-- The text is taken off the stack even when the choice is not shown.
	local startText, choiceOnlyText = "", ""
	local tags: { string } = {}
	if choicePoint.hasChoiceOnlyContent then
		choiceOnlyText = popChoiceText(state, tags)
	end
	if choicePoint.hasStartContent then
		startText = popChoiceText(state, tags)
	end

	if choicePoint.onceOnly then
		local target = Objects.choiceTarget(choicePoint)
		if target and StoryState.visitCount(state, target) > 0 then
			isShown = false
		end
	end
	if not isShown then
		return nil
	end

	return {
		text = Text.trim(startText .. choiceOnlyText),
		index = 1,
		tags = if #tags > 0 then tags else nil,
		sourcePath = Objects.path(choicePoint).componentsString,
		isInvisibleDefault = choicePoint.isInvisibleDefault,
		targetPath = Objects.choicePath(choicePoint),
		-- Where the story was when it offered the choice. The thread may be gone
		-- by the time the choice is made.
		threadAtGeneration = CallStack.forkThread(StoryState.callStack(state)),
		originalThreadIndex = 0,
	}
end

-- Moves to the next content in the container, or after the container when that
-- was the last. Returns false at the end of the content.
local function incrementPointer(state: StoryState): boolean
	local element = CallStack.currentElement(StoryState.callStack(state))
	local container = element.currentPointer.container :: Container
	local index = element.currentPointer.index + 1

	while index >= #container.content do
		local parent = container.parent
		local indexInParent = if parent then Objects.indexInParent(parent, container) else -1
		if parent == nil or indexInParent == -1 then
			element.currentPointer = NULL_POINTER
			return false
		end
		container = parent
		index = indexInParent + 1
	end
	element.currentPointer = { container = container, index = index }
	return true
end

local function nextContent(self: Story)
	local state = self.state
	while true do
		StoryState.setPreviousPointer(state, StoryState.currentPointer(state))

		if state.divertedPointer.container then
			StoryState.setCurrentPointer(state, state.divertedPointer)
			state.divertedPointer = NULL_POINTER
			visitChangedContainers(self)
			if StoryState.currentPointer(state).container then
				return
			end
		end

		if incrementPointer(state) then
			return
		end

		-- At the end of the content: return from a function or a thread, and move
		-- on from the place it was started.
		local callStack = StoryState.callStack(state)
		if CallStack.canPop(callStack, PushPopType.Function) then
			StoryState.popCallStack(state, PushPopType.Function)
			if StoryState.inExpressionEvaluation(state) then
				StoryState.pushEvaluation(state, Objects.newVoid())
			end
		elseif CallStack.canPopThread(callStack) then
			CallStack.popThread(callStack)
		else
			StoryState.tryExitFunctionFromGame(state)
			return
		end
		if StoryState.currentPointer(state).container == nil then
			return
		end
	end
end

local function step(self: Story)
	local state = self.state
	local pointer = StoryState.currentPointer(state)
	if pointer.container == nil then
		return
	end

	-- Go to the first piece of content in a container.
	local object = Objects.resolvePointer(pointer)
	while object and object.kind == "Container" do
		visitContainer(self, object, true)
		if #object.content == 0 then
			break
		end
		pointer = Objects.startOf(object)
		object = Objects.resolvePointer(pointer)
	end
	StoryState.setCurrentPointer(state, pointer)

	local isLogic = object ~= nil and performLogic(self, object)
	-- An external function that used the story can have replaced its state.
	state = self.state
	if StoryState.currentPointer(state).container == nil then
		return
	end

	if object and object.kind == "ChoicePoint" then
		local choice = processChoice(self, object)
		if choice then
			table.insert(StoryState.generatedChoices(state), choice)
		end
	elseif object and not isLogic and object.kind ~= "Container" then
		local content: Object = object
		if object.kind == "VariablePointer" and object.contextIndex == -1 then
			-- Make the pointer refer to the variable in the current context.
			local context = CallStack.contextForVariable(StoryState.callStack(state), object.value)
			content = Objects.newVariablePointer(object.value, context)
		end
		if StoryState.inExpressionEvaluation(state) then
			StoryState.pushEvaluation(state, content)
		else
			StoryState.pushToOutput(state, content)
		end
	end

	nextContent(self)

	-- A thread starts after the move, so that it returns to the next content.
	if object and object.kind == "ControlCommand" and object.command == "StartThread" then
		CallStack.pushThread(StoryState.callStack(state))
	end
end

-- Continuing ---------------------------------------------------------------

-- Follows a default choice (`* ->`) when it is the only one left.
local function tryFollowDefaultInvisibleChoice(self: Story)
	local state = self.state
	local choices = StoryState.generatedChoices(state)
	if #choices == 0 then
		return
	end
	for _, choice in choices do
		if not choice.isInvisibleDefault then
			return
		end
	end

	local choice = choices[1]
	local callStack = StoryState.callStack(state)
	CallStack.setCurrentThread(callStack, choice.threadAtGeneration :: CallStack.Thread)
	-- If the story returns to the snapshot, the choice has to be as it was.
	if self._stateSnapshotAtLastNewline then
		CallStack.setCurrentThread(callStack, CallStack.forkThread(callStack))
	end
	choosePath(self, choice.targetPath, false)
end

type OutputChange = "NoChange" | "ExtendedBeyondNewline" | "NewlineRemoved"

local function outputChangeSince(snapshot: StoryState, current: StoryState): OutputChange
	local previousText, text = snapshot.currentText, current.currentText
	local previousTagCount, tagCount = #snapshot.currentTags, #current.currentTags

	local newlineStillExists = #previousText > 0 and string.byte(text, #previousText) == 10
	if not newlineStillExists then
		return "NewlineRemoved"
	elseif previousTagCount == tagCount and #previousText == #text then
		return "NoChange"
	elseif tagCount > previousTagCount or string.find(text, "[^ \t]", #previousText + 1) then
		return "ExtendedBeyondNewline"
	end
	-- Only whitespace was added, so glue can still remove the newline.
	return "NoChange"
end

-- Returns true when a line is complete.
local function continueSingleStep(self: Story): boolean
	step(self)

	local state = self.state
	if
		not StoryState.canContinue(state)
		and not CallStack.isEvaluatingFromGame(StoryState.callStack(state))
	then
		tryFollowDefaultInvisibleChoice(self)
	end

	if StoryState.inStringEvaluation(state) then
		return false
	end

	local snapshot = self._stateSnapshotAtLastNewline
	if snapshot then
		local change = outputChangeSince(snapshot, state)
		if change == "ExtendedBeyondNewline" or self._sawLookaheadUnsafeFunctionAfterNewline then
			restoreSnapshot(self)
			return true
		elseif change == "NewlineRemoved" then
			discardSnapshot(self)
		end
	end

	if StoryState.outputEndsInNewline(state) then
		if not StoryState.canContinue(state) then
			discardSnapshot(self)
		elseif self._stateSnapshotAtLastNewline == nil then
			takeSnapshot(self)
		end
	end
	return false
end

-- Runs until a line is complete, the story stops, or the time is up.
local function runSteps(self: Story, millisecondsLimit: number): boolean
	local start = os.clock()
	repeat
		if continueSingleStep(self) then
			return true
		end
		if self._asyncContinueActive and (os.clock() - start) * 1000 > millisecondsLimit then
			break
		end
	until not StoryState.canContinue(self.state)
	return false
end

local function checkEndOfContent(self: Story)
	local state = self.state
	local callStack = StoryState.callStack(state)
	if CallStack.canPopThread(callStack) then
		addError(
			self,
			"Thread available to pop, threads should always be flat by the end of evaluation?",
			false
		)
	end

	callStack = StoryState.callStack(state)
	if #StoryState.generatedChoices(state) == 0 and not state.didSafeExit then
		local message =
			"unexpectedly reached end of content for unknown reason. Please debug compiler!"
		if CallStack.canPop(callStack, PushPopType.Tunnel) then
			message =
				"unexpectedly reached end of content. Do you need a '->->' to return from a tunnel?"
		elseif CallStack.canPop(callStack, PushPopType.Function) then
			message = "unexpectedly reached end of content. Do you need a '~ return'?"
		elseif not CallStack.canPop(callStack) then
			message = "ran out of content. Do you need a '-> DONE' or '-> END'?"
		end
		addError(self, message, false)
	end
end

local function reportErrors(self: Story)
	local state = self.state
	local errors: { string } = state.currentErrors or {}
	local warnings: { string } = state.currentWarnings or {}
	if #errors == 0 and #warnings == 0 then
		return
	end

	local onError = self.onError
	if onError then
		for _, message in errors do
			onError(message, "Error")
		end
		for _, message in warnings do
			onError(message, "Warning")
		end
		StoryState.resetErrors(self.state)
		return
	end

	local counts: { string } = {}
	if #errors > 0 then
		table.insert(counts, `{#errors} {if #errors == 1 then "error" else "errors"}`)
	end
	if #warnings > 0 then
		table.insert(counts, `{#warnings} {if #warnings == 1 then "warning" else "warnings"}`)
	end
	self:throwStoryError(
		`Ink had {table.concat(counts, " and ")}. It is strongly suggested that you assign an error handler to story.onError. The first issue was: {errors[1] or warnings[1]}`
	)
end

local function continueInternal(self: Story, millisecondsLimit: number)
	local isTimeLimited = millisecondsLimit > 0

	if not self._asyncContinueActive then
		if not StoryState.canContinue(self.state) then
			error("Can't continue - should check canContinue before calling Continue", 3)
		end
		self._asyncContinueActive = isTimeLimited
		self.state.didSafeExit = false
		StoryState.resetOutput(self.state)
		-- The story can call the game, which can call the story again. Observers
		-- are told about changes after the outermost call.
		if self._recursiveContinueCount == 0 then
			VariablesState.startObservation(self.state.variables)
		end
	elseif not isTimeLimited then
		self._asyncContinueActive = false
	end

	self._recursiveContinueCount += 1
	local ok, result = pcall(runSteps, self, millisecondsLimit)
	if not ok then
		if not StoryException.is(result) then
			self._recursiveContinueCount -= 1
			error(result, 0)
		end
		addError(self, (result :: any).message, false)
	end

	local changedVariables: OrderedMap.OrderedMap<string, Object>? = nil
	local isLineComplete = ok and result == true
	if isLineComplete or not StoryState.canContinue(self.state) then
		if self._stateSnapshotAtLastNewline then
			restoreSnapshot(self)
		end
		if not StoryState.canContinue(self.state) then
			checkEndOfContent(self)
		end
		self.state.didSafeExit = false
		self._sawLookaheadUnsafeFunctionAfterNewline = false
		if self._recursiveContinueCount == 1 then
			changedVariables = VariablesState.completeObservation(self.state.variables)
		end
		self._asyncContinueActive = false
		if self.onDidContinue then
			self.onDidContinue()
		end
	end
	self._recursiveContinueCount -= 1

	reportErrors(self)

	if changedVariables then
		VariablesState.notifyObservers(self.state.variables, changedVariables)
	end
end

-- Runs the story for at most about the given time in milliseconds. While
-- `asyncContinueComplete` is false, call it again to go on with the same line.
-- Without a limit (0) it is the same as `Continue`.
function methods.ContinueAsync(self: Story, millisecondsLimit: number)
	if not self._hasValidatedExternals then
		self:ValidateExternalBindings()
	end
	continueInternal(self, millisecondsLimit)
end

-- Runs the story up to the end of the next line, and returns that line. Only
-- possible while `canContinue` is true.
function methods.Continue(self: Story): string
	methods.ContinueAsync(self, 0)
	return self.state.currentText
end

-- Runs the story up to the next choices or its end, and returns all the text.
function methods.ContinueMaximally(self: Story): string
	assertNotInAsync(self, "ContinueMaximally")
	local lines: { string } = {}
	while StoryState.canContinue(self.state) do
		local line: string = methods.Continue(self)
		table.insert(lines, line)
	end
	return table.concat(lines)
end

-- Resetting ----------------------------------------------------------------

-- Goes back to the beginning, as if the story was just created.
function methods.ResetState(self: Story)
	assertNotInAsync(self, "ResetState")
	self._stateSnapshotAtLastNewline = nil
	self.state = StoryState.new(self :: any)
	self.state.variables.onVariableChanged = function(name, value)
		local observers = self._variableObservers[name]
		if observers then
			if not Objects.isValue(value) then
				error("Tried to get the value of a variable that isn't a standard type", 0)
			end
			-- A copy, because observers can remove themselves.
			for _, observer in table.clone(observers) do
				observer(name, HostValues.toHost(value :: any))
			end
		end
	end

	-- Run the declarations of global variables.
	if knotWithName(self, "global decl") then
		local pointer = StoryState.currentPointer(self.state)
		choosePath(self, Path.parse("global decl"), false)
		continueInternal(self, 0)
		StoryState.setCurrentPointer(self.state, pointer)
	end
	VariablesState.snapshotDefaults(self.state.variables)
end

-- Leaves all tunnels, functions and threads, and drops the current choices.
function methods.ResetCallstack(self: Story)
	assertNotInAsync(self, "ResetCallstack")
	StoryState.forceEnd(self.state)
end

-- Choosing -----------------------------------------------------------------

-- Makes a choice by its position in `currentChoices`, which is also its `index`.
function methods.ChooseChoiceIndex(self: Story, index: number)
	local choice = self.currentChoices[index]
	if choice == nil then
		error("choice out of range", 2)
	end
	if self.onMakeChoice then
		self.onMakeChoice(choice)
	end
	CallStack.setCurrentThread(
		StoryState.callStack(self.state),
		choice.threadAtGeneration :: CallStack.Thread
	)
	choosePath(self, choice.targetPath, true)
end

-- Goes to a knot, or to a stitch with "knot.stitch". Further arguments are
-- passed to its parameters. The story leaves any tunnels, functions and threads
-- that it is in, unless `resetCallstack` is false.
function methods.ChoosePathString(self: Story, path: string, resetCallstack: boolean?, ...: any)
	assertNotInAsync(self, "call ChoosePathString right now")
	local arguments = table.pack(...)
	if self.onChoosePathString then
		self.onChoosePathString(path, { ... })
	end
	if resetCallstack ~= false then
		methods.ResetCallstack(self)
	else
		local callStack = StoryState.callStack(self.state)
		local element = CallStack.currentElement(callStack)
		if element.type == PushPopType.Function then
			local container = element.currentPointer.container
			local detail = if container then `({Objects.path(container)}) ` else ""
			error(
				`Story was running a function {detail}when you called ChoosePathString({path}) - this is almost certainly not not what you want! Full stack trace: \n{CallStack.trace(
					callStack
				)}`,
				2
			)
		end
	end
	StoryState.pushArguments(self.state, arguments)
	choosePath(self, Path.parse(path), true)
end

-- Functions ----------------------------------------------------------------

-- Whether the story has a function, or a knot, of this name.
function methods.HasFunction(self: Story, functionName: string): boolean
	return knotWithName(self, functionName) ~= nil
end

-- Calls a function of the story. Returns its return value and the text that it
-- printed.
function methods.EvaluateFunction(self: Story, functionName: string, ...: any): (any, string)
	local arguments = table.pack(...)
	if self.onEvaluateFunction then
		self.onEvaluateFunction(functionName, { ... })
	end
	assertNotInAsync(self, "evaluate a function")

	local container = knotWithName(self, functionName)
	if container == nil then
		error(`Function doesn't exist: '{functionName}'`, 2)
	end

	-- This can be called while the story is running, by an external function.
	local outputBefore = StoryState.outputStream(self.state)
	StoryState.resetOutput(self.state)
	StoryState.startFunctionFromGame(self.state, container :: Container, arguments)

	local lines: { string } = {}
	while StoryState.canContinue(self.state) do
		local line: string = methods.Continue(self)
		table.insert(lines, line)
	end
	local textOutput = table.concat(lines)

	StoryState.resetOutput(self.state, outputBefore)
	local result = StoryState.completeFunctionFromGame(self.state)
	if self.onCompleteEvaluateFunction then
		self.onCompleteEvaluateFunction(functionName, { ... }, textOutput, result)
	end
	return result, textOutput
end

-- Provides the Luau function for an EXTERNAL declaration. The story runs ahead
-- of the line it shows, to look for glue. A function that is `lookaheadSafe` may
-- be called at that point, earlier than expected and more than once. Others,
-- which is the default, are called only when the story really gets there.
function methods.BindExternalFunction(
	self: Story,
	functionName: string,
	call: ExternalFunction,
	lookaheadSafe: boolean?
)
	assertNotInAsync(self, "bind an external function")
	if self._externals[functionName] then
		error(`Function '{functionName}' has already been bound.`, 2)
	end
	self._externals[functionName] = { call = call, lookaheadSafe = lookaheadSafe == true }
end

-- Removes the Luau function of an EXTERNAL declaration. Raises an error if none
-- is bound.
function methods.UnbindExternalFunction(self: Story, functionName: string)
	assertNotInAsync(self, "unbind an external a function")
	if self._externals[functionName] == nil then
		error(`Function '{functionName}' has not been bound.`, 2)
	end
	self._externals[functionName] = nil
end

-- Checks that every EXTERNAL function is bound, or has a fallback in ink when
-- `allowExternalFunctionFallbacks` is set. The first `Continue` does this too.
function methods.ValidateExternalBindings(self: Story)
	local missing: { string } = {}

	local function visit(object: Object)
		if object.kind == "Container" then
			for _, child in object.content do
				if child.kind ~= "Container" or not Objects.hasValidName(child) then
					visit(child)
				end
			end
			for _, name in object.namedContent.keys do
				visit(object.namedContent.values[name])
			end
		elseif object.kind == "Divert" and object.isExternal then
			local name = Objects.divertTargetPathString(object) :: string
			local hasFallback = self.allowExternalFunctionFallbacks
				and knotWithName(self, name) ~= nil
			if
				self._externals[name] == nil
				and not hasFallback
				and not table.find(missing, name)
			then
				table.insert(missing, name)
			end
		end
	end
	visit(self._mainContentContainer)

	self._hasValidatedExternals = true
	if #missing > 0 then
		local plural = if #missing > 1 then "s" else ""
		local reason = if self.allowExternalFunctionFallbacks
			then ", and no fallback ink function found."
			else " (ink fallbacks disabled)"
		self:throwStoryError(
			`ERROR: Missing function binding for external{plural}: '{table.concat(missing, "', '")}' {reason}`
		)
	end
end

-- Observing variables ------------------------------------------------------

-- Calls a function with the name and the new value whenever a global variable
-- has changed. Changes made by the story are reported once, after `Continue`.
function methods.ObserveVariable(self: Story, variableName: string, observer: VariableObserver)
	assertNotInAsync(self, "observe a new variable")
	if not VariablesState.globalExists(self.state.variables, variableName) then
		error(
			`Cannot observe variable '{variableName}' because it wasn't declared in the ink story.`,
			2
		)
	end
	local observers = self._variableObservers[variableName] or {}
	table.insert(observers, observer)
	self._variableObservers[variableName] = observers
end

-- Calls one function for changes of several global variables.
function methods.ObserveVariables(
	self: Story,
	variableNames: { string },
	observer: VariableObserver
)
	for _, variableName in variableNames do
		methods.ObserveVariable(self, variableName, observer)
	end
end

-- Stops calling an observer. Without a variable name, it is removed from all
-- variables. Without an observer, all observers of the variable are removed.
function methods.RemoveVariableObserver(
	self: Story,
	observer: VariableObserver?,
	variableName: string?
)
	assertNotInAsync(self, "remove a variable observer")
	if observer == nil then
		if variableName ~= nil then
			self._variableObservers[variableName] = nil
		end
		return
	end
	for name, observers in self._variableObservers do
		if variableName == nil or name == variableName then
			local position = table.find(observers, observer)
			if position then
				table.remove(observers, position)
			end
		end
	end
end

-- Tags ---------------------------------------------------------------------

-- The tags at the top of a knot or stitch, or nil when there are none.
function methods.TagsForContentAtPath(self: Story, pathString: string): { string }?
	local container = self:contentAtPath(Path.parse(pathString))
	while container.kind == "Container" do
		local first = container.content[1]
		if first == nil or first.kind ~= "Container" then
			break
		end
		container = first
	end
	if container.kind ~= "Container" then
		return nil
	end

	local tags: { string }? = nil
	local inTag = false
	for _, object in container.content do
		if object.kind == "ControlCommand" then
			if object.command == "BeginTag" then
				inTag = true
			elseif object.command == "EndTag" then
				inTag = false
			end
		elseif not inTag then
			break
		elseif object.kind == "String" then
			local list: { string } = tags or {}
			table.insert(list, object.value)
			tags = list
		else
			self:throwStoryError(
				"Tag contained non-text content. Only plain text is allowed when using globalTags or TagsAtContentPath. If you want to evaluate dynamic content, you need to use story.Continue()."
			)
		end
	end
	return tags
end

-- The tags at the top of the story
function getters.globalTags(self: Story): { string }?
	return methods.TagsForContentAtPath(self, "")
end

-- Flows --------------------------------------------------------------------

-- Goes to another flow. Flows are separate positions in the same story, with
-- their own output and choices, that share its variables. A flow is created when
-- it is first used.
function methods.SwitchFlow(self: Story, flowName: string)
	assertNotInAsync(self, "switch flow")
	if self._asyncSaving then
		error(`Story is already in background saving mode, can't switch flow to {flowName}`, 2)
	end
	StoryState.switchFlow(self.state, flowName)
end

-- Goes back to the flow that the story started with.
function methods.SwitchToDefaultFlow(self: Story)
	StoryState.switchToDefaultFlow(self.state)
end

-- Removes a flow with its position and choices. If it is the current one, the
-- story goes back to the default flow, which cannot be removed.
function methods.RemoveFlow(self: Story, flowName: string)
	StoryState.removeFlow(self.state, flowName)
end

-- Saving while playing -----------------------------------------------------

-- Returns the current state for saving it over several frames, and lets the
-- story go on in the meantime. Call `BackgroundSaveComplete` afterwards.
function methods.CopyStateForBackgroundThreadSave(self: Story): StoryState
	assertNotInAsync(self, "start saving on a background thread")
	if self._asyncSaving then
		error(
			"Story is already in background saving mode, can't call CopyStateForBackgroundThreadSave again!",
			2
		)
	end
	local stateToSave = self.state
	self.state = StoryState.copyAndStartPatching(stateToSave, true)
	self._asyncSaving = true
	return stateToSave
end

-- Ends a save that `CopyStateForBackgroundThreadSave` started.
function methods.BackgroundSaveComplete(self: Story)
	-- When there is a snapshot, the changes are applied once it is dealt with.
	if self._stateSnapshotAtLastNewline == nil then
		StoryState.applyAnyPatch(self.state)
	end
	self._asyncSaving = false
end

-- Debugging ----------------------------------------------------------------

-- An outline of the compiled story, with an arrow at the current position.
function methods.BuildStringOfHierarchy(self: Story): string
	local current = Objects.resolvePointer(StoryState.currentPointer(self.state))
	return Objects.describeHierarchy(self._mainContentContainer, current)
end

return Story
