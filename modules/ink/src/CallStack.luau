--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The threads of a story, each with its own stack of tunnels and functions.

local Objects = require("./Objects")
local OrderedMap = require("./OrderedMap")
local Path = require("./Path")
local Serialisation = require("./Serialisation")
local SimpleJson = require("./SimpleJson")

type Object = Objects.Object
type Pointer = Objects.Pointer
type PushPopType = Objects.PushPopType
type Variables = OrderedMap.OrderedMap<string, Object>

local PushPopType = Objects.PushPopType

export type Element = {
	type: PushPopType,
	currentPointer: Pointer,
	inExpressionEvaluation: boolean,
	temporaryVariables: Variables,
	-- For a function that the game evaluates: the height of the evaluation stack
	-- at its start. Anything above that is its return value.
	evaluationStackHeightWhenPushed: number,
	-- Where the output of a function starts, counted from 0, until it has
	-- produced text. After that, -1. Used to trim whitespace around its output.
	functionStartInOutputStream: number,
}

export type Thread = {
	elements: { Element },
	index: number,
	previousPointer: Pointer,
}

export type CallStack = {
	threads: { Thread },
	threadCounter: number,
	startOfRoot: Pointer,
}

-- The part of a story that is needed to load a thread.
export type StoryContext = {
	contentAtPath: (self: any, path: Path.Path) -> (Object, boolean),
	pointerAtPath: (self: any, path: Path.Path) -> Pointer,
	addWarning: (self: any, message: string) -> (),
	mainContentContainer: Objects.Container,
}

local CallStack = {}

local function newElement(
	elementType: PushPopType,
	pointer: Pointer,
	inExpressionEvaluation: boolean
): Element
	return {
		type = elementType,
		currentPointer = pointer,
		inExpressionEvaluation = inExpressionEvaluation,
		temporaryVariables = OrderedMap.new() :: any,
		evaluationStackHeightWhenPushed = 0,
		functionStartInOutputStream = 0,
	}
end

-- Threads ------------------------------------------------------------------

function CallStack.copyThread(thread: Thread): Thread
	local elements = table.create(#thread.elements) :: { Element }
	for i, element in thread.elements do
		local copy = table.clone(element)
		copy.temporaryVariables = OrderedMap.copy(element.temporaryVariables)
		elements[i] = copy
	end
	return {
		elements = elements,
		index = thread.index,
		previousPointer = thread.previousPointer,
	}
end

local function loadPointer(values: { [string]: any }, story: StoryContext): Pointer
	local pathText = values["cPath"]
	if pathText == nil then
		return Objects.NULL_POINTER
	end

	local object, isApproximate = story:contentAtPath(Path.parse(pathText))
	local container = if object.kind == "Container" then object else nil
	if isApproximate then
		local message =
			`When loading state, exact internal story location couldn't be found: '{pathText}'`
		if container then
			message ..= `, so it was approximated to '{Objects.path(container)}' to recover.`
		else
			message ..= " and it may not be recoverable."
		end
		story:addWarning(`{message} Has the story changed since this save data was created?`)
	end
	local index = SimpleJson.expect(values["idx"], "number", "idx")
	return { container = container, index = index }
end

function CallStack.loadThread(json: SimpleJson.JsonObject, story: StoryContext): Thread
	local elements: { Element } = {}
	for _, elementJson in SimpleJson.expect(json.values["callstack"], "array", "callstack") do
		local values = SimpleJson.expect(elementJson, "object", "callstack").values
		local elementType = values["type"]
		if elementType ~= 0 and elementType ~= 1 and elementType ~= 2 then
			error("expected type to be 0, 1 or 2", 0)
		end
		local isEvaluating = SimpleJson.expect(values["exp"], "boolean", "exp")
		local element = newElement(elementType, loadPointer(values, story), isEvaluating)
		if values["temp"] ~= nil then
			element.temporaryVariables = Serialisation.readObjectMap(values["temp"])
		end
		table.insert(elements, element)
	end

	if #elements == 0 then
		error("expected callstack to have elements", 0)
	end

	local previousPath = json.values["previousContentObject"]
	return {
		elements = elements,
		index = SimpleJson.expect(json.values["threadIndex"], "number", "threadIndex"),
		previousPointer = if previousPath ~= nil
			then story:pointerAtPath(Path.parse(previousPath))
			else Objects.NULL_POINTER,
	}
end

function CallStack.writeThread(writer: SimpleJson.Writer, thread: Thread)
	SimpleJson.objectStart(writer)
	SimpleJson.property(writer, "callstack")
	SimpleJson.arrayStart(writer)
	for _, element in thread.elements do
		SimpleJson.objectStart(writer)
		local container = element.currentPointer.container
		if container then
			SimpleJson.property(writer, "cPath")
			SimpleJson.writeString(writer, Objects.path(container).componentsString)
			SimpleJson.property(writer, "idx")
			SimpleJson.writeInt(writer, element.currentPointer.index)
		end
		SimpleJson.property(writer, "exp")
		SimpleJson.writeBool(writer, element.inExpressionEvaluation)
		SimpleJson.property(writer, "type")
		SimpleJson.writeInt(writer, element.type)
		if #element.temporaryVariables.keys > 0 then
			SimpleJson.property(writer, "temp")
			Serialisation.writeObjectMap(writer, element.temporaryVariables)
		end
		SimpleJson.objectEnd(writer)
	end
	SimpleJson.arrayEnd(writer)

	SimpleJson.property(writer, "threadIndex")
	SimpleJson.writeInt(writer, thread.index)

	local previous = Objects.resolvePointer(thread.previousPointer)
	if previous then
		SimpleJson.property(writer, "previousContentObject")
		SimpleJson.writeString(writer, Objects.path(previous).componentsString)
	end
	SimpleJson.objectEnd(writer)
end

-- The stack ----------------------------------------------------------------

function CallStack.reset(stack: CallStack)
	stack.threads = {
		{
			elements = { newElement(PushPopType.Tunnel, stack.startOfRoot, false) },
			index = 0,
			previousPointer = Objects.NULL_POINTER,
		},
	}
end

function CallStack.new(root: Objects.Container): CallStack
	local stack: CallStack = {
		threads = {},
		threadCounter = 0,
		startOfRoot = Objects.startOf(root),
	}
	CallStack.reset(stack)
	return stack
end

function CallStack.copy(stack: CallStack): CallStack
	local threads = table.create(#stack.threads) :: { Thread }
	for i, thread in stack.threads do
		threads[i] = CallStack.copyThread(thread)
	end
	return {
		threads = threads,
		threadCounter = stack.threadCounter,
		startOfRoot = stack.startOfRoot,
	}
end

function CallStack.load(stack: CallStack, json: SimpleJson.JsonObject, story: StoryContext)
	local threads: { Thread } = {}
	local values = SimpleJson.expect(json, "object", "callstack").values
	for _, threadJson in SimpleJson.expect(values["threads"], "array", "threads") do
		table.insert(threads, CallStack.loadThread(threadJson, story))
	end
	if #threads == 0 then
		error("expected callstack to have threads", 0)
	end
	stack.threads = threads
	stack.threadCounter = SimpleJson.expect(values["threadCounter"], "number", "threadCounter")
	stack.startOfRoot = Objects.startOf(story.mainContentContainer)
end

function CallStack.write(writer: SimpleJson.Writer, stack: CallStack)
	SimpleJson.objectStart(writer)
	SimpleJson.property(writer, "threads")
	SimpleJson.arrayStart(writer)
	for _, thread in stack.threads do
		CallStack.writeThread(writer, thread)
	end
	SimpleJson.arrayEnd(writer)
	SimpleJson.property(writer, "threadCounter")
	SimpleJson.writeInt(writer, stack.threadCounter)
	SimpleJson.objectEnd(writer)
end

function CallStack.currentThread(stack: CallStack): Thread
	return stack.threads[#stack.threads]
end

function CallStack.setCurrentThread(stack: CallStack, thread: Thread)
	stack.threads = { thread }
end

function CallStack.elements(stack: CallStack): { Element }
	return stack.threads[#stack.threads].elements
end

function CallStack.currentElement(stack: CallStack): Element
	local elements = stack.threads[#stack.threads].elements
	return elements[#elements]
end

function CallStack.pushThread(stack: CallStack)
	table.insert(stack.threads, CallStack.forkThread(stack))
end

-- A copy of the current thread with a new index, not added to the stack.
function CallStack.forkThread(stack: CallStack): Thread
	local thread = CallStack.copyThread(CallStack.currentThread(stack))
	stack.threadCounter += 1
	thread.index = stack.threadCounter
	return thread
end

function CallStack.canPopThread(stack: CallStack): boolean
	return #stack.threads > 1 and not CallStack.isEvaluatingFromGame(stack)
end

function CallStack.popThread(stack: CallStack)
	if not CallStack.canPopThread(stack) then
		error("Can't pop thread", 0)
	end
	table.remove(stack.threads)
end

function CallStack.isEvaluatingFromGame(stack: CallStack): boolean
	return CallStack.currentElement(stack).type == PushPopType.FunctionEvaluationFromGame
end

function CallStack.threadWithIndex(stack: CallStack, index: number): Thread?
	for _, thread in stack.threads do
		if thread.index == index then
			return thread
		end
	end
	return nil
end

function CallStack.push(
	stack: CallStack,
	elementType: PushPopType,
	evaluationStackHeight: number,
	outputStreamLength: number
)
	-- The new element starts at the same place, but outside of any expression.
	local element = newElement(elementType, CallStack.currentElement(stack).currentPointer, false)
	element.evaluationStackHeightWhenPushed = evaluationStackHeight
	element.functionStartInOutputStream = outputStreamLength
	table.insert(CallStack.elements(stack), element)
end

function CallStack.canPop(stack: CallStack, elementType: PushPopType?): boolean
	if #CallStack.elements(stack) <= 1 then
		return false
	end
	return elementType == nil or CallStack.currentElement(stack).type == elementType
end

function CallStack.pop(stack: CallStack, elementType: PushPopType?)
	if not CallStack.canPop(stack, elementType) then
		error("Mismatched push/pop in Callstack", 0)
	end
	table.remove(CallStack.elements(stack))
end

-- Temporary variables ------------------------------------------------------

local function elementForContext(stack: CallStack, contextIndex: number): Element
	local elements = CallStack.elements(stack)
	local element = elements[if contextIndex == -1 then #elements else contextIndex]
	if element == nil then
		error("Temporary variable refers to a part of the call stack that doesn't exist", 0)
	end
	return element
end

function CallStack.getTemporary(stack: CallStack, name: string, contextIndex: number): Object?
	return elementForContext(stack, contextIndex).temporaryVariables.values[name]
end

function CallStack.setTemporary(
	stack: CallStack,
	name: string,
	value: Object,
	declareNew: boolean,
	contextIndex: number
)
	local variables = elementForContext(stack, contextIndex).temporaryVariables
	local oldValue = variables.values[name]
	if not declareNew and oldValue == nil then
		error(`Could not find temporary variable to set: {name}`, 0)
	end
	OrderedMap.set(variables, name, Objects.prepareForAssignment(oldValue, value))
end

-- The context index for a variable named in the current element: its position
-- when it is a temporary variable there, otherwise 0 for a global one.
function CallStack.contextForVariable(stack: CallStack, name: string): number
	if CallStack.currentElement(stack).temporaryVariables.values[name] ~= nil then
		return #CallStack.elements(stack)
	end
	return 0
end

-- A description of all threads for debugging.
function CallStack.trace(stack: CallStack): string
	local lines: { string } = {}
	for t, thread in stack.threads do
		local current = if t == #stack.threads then "(current) " else ""
		table.insert(lines, `=== THREAD {t}/{#stack.threads} {current}===\n`)
		for _, element in thread.elements do
			table.insert(
				lines,
				if element.type == PushPopType.Function then "  [FUNCTION] " else "  [TUNNEL] "
			)
			local container = element.currentPointer.container
			if container then
				table.insert(lines, `<SOMEWHERE IN {Objects.path(container)}>\n`)
			end
		end
	end
	return table.concat(lines)
end

return CallStack
