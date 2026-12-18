--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The objects that make up a compiled story. `kind` tells them apart. Indexes
-- into containers are counted from 0, as they are in compiled stories. The path
-- of an object is worked out when it is first asked for, and kept in `cachedPath`.

local InkList = require("./InkList")
local ListDefinition = require("./ListDefinition")
local Numbers = require("./Numbers")
local OrderedMap = require("./OrderedMap")
local Path = require("./Path")
local StoryException = require("./StoryException")
local Text = require("./Text")

type Path = Path.Path
type InkList = InkList.InkList
type InkListItem = ListDefinition.InkListItem

export type SourceLocation = { file: string?, line: number }

export type Container = {
	kind: "Container",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	name: string?,
	content: { Object },
	namedContent: OrderedMap.OrderedMap<string, Container>,
	visitsShouldBeCounted: boolean,
	turnIndexShouldBeCounted: boolean,
	countingAtStartOnly: boolean,
}

-- Values
export type BoolValue = {
	kind: "Bool",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	value: boolean,
}
export type IntValue = {
	kind: "Int",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	value: number,
}
export type FloatValue = {
	kind: "Float",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	value: number,
}
export type StringValue = {
	kind: "String",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	value: string,
	isNewline: boolean,
	isInlineWhitespace: boolean,
}
export type ListValue = {
	kind: "List",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	value: InkList,
}
export type DivertTargetValue = {
	kind: "DivertTarget",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	value: Path,
}
export type VariablePointerValue = {
	kind: "VariablePointer",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	value: string,
	-- Where the variable is: -1 when that is not known yet, 0 for a global,
	-- otherwise the position of its element on the call stack, counted from 1.
	contextIndex: number,
}
export type Value =
	BoolValue
	| IntValue
	| FloatValue
	| StringValue
	| ListValue
	| DivertTargetValue
	| VariablePointerValue

-- The points where the call stack can be pushed and popped. The numbers are
-- those used in saved states.
export type PushPopType = number

export type Divert = {
	kind: "Divert",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	targetPath: Path?,
	targetPointer: Pointer?,
	variableDivertName: string?,
	pushesToStack: boolean,
	stackPushType: PushPopType,
	isExternal: boolean,
	externalArgs: number,
	isConditional: boolean,
}

export type ChoicePoint = {
	kind: "ChoicePoint",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	pathOnChoice: Path,
	hasCondition: boolean,
	hasStartContent: boolean,
	hasChoiceOnlyContent: boolean,
	isInvisibleDefault: boolean,
	onceOnly: boolean,
}

export type ControlCommand = {
	kind: "ControlCommand",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	command: string,
}
export type NativeFunctionCall = {
	kind: "NativeFunctionCall",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	name: string,
}
export type VariableAssignment = {
	kind: "VariableAssignment",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	variableName: string,
	isNewDeclaration: boolean,
	isGlobal: boolean,
}
export type VariableReference = {
	kind: "VariableReference",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	name: string?,
	pathForCount: Path?,
}
export type Glue = {
	kind: "Glue",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
}
export type Void = {
	kind: "Void",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
}
export type Tag = {
	kind: "Tag",
	parent: Container?,
	cachedPath: Path?,
	source: SourceLocation?,
	text: string,
}

export type Object =
	Container
	| Value
	| Divert
	| ChoicePoint
	| ControlCommand
	| NativeFunctionCall
	| VariableAssignment
	| VariableReference
	| Glue
	| Void
	| Tag

-- A position in the story: a container and an index into it. An index of -1 is
-- the container itself. Pointers are not changed after they are created.
export type Pointer = {
	read container: Container?,
	read index: number,
}

local Objects = {}

Objects.PushPopType = table.freeze({
	Tunnel = 0,
	Function = 1,
	FunctionEvaluationFromGame = 2,
})

-- Constructors -------------------------------------------------------------

function Objects.newContainer(): Container
	return {
		kind = "Container",
		content = {},
		namedContent = OrderedMap.new(),
		visitsShouldBeCounted = false,
		turnIndexShouldBeCounted = false,
		countingAtStartOnly = false,
	} :: any
end

function Objects.newBool(value: boolean): BoolValue
	return { kind = "Bool", value = value } :: any
end

function Objects.newInt(value: number): IntValue
	return { kind = "Int", value = value } :: any
end

function Objects.newFloat(value: number): FloatValue
	return { kind = "Float", value = value } :: any
end

function Objects.newString(value: string): StringValue
	return {
		kind = "String",
		value = value,
		isNewline = value == "\n",
		isInlineWhitespace = not string.find(value, "[^ \t]"),
	} :: any
end

-- Takes a copy of the list.
function Objects.newList(list: InkList): ListValue
	return { kind = "List", value = InkList.copy(list) } :: any
end

function Objects.newListFromItem(item: InkListItem?): ListValue
	return { kind = "List", value = InkList.fromItem(item) } :: any
end

function Objects.newDivertTarget(path: Path): DivertTargetValue
	return { kind = "DivertTarget", value = path } :: any
end

function Objects.newVariablePointer(name: string, contextIndex: number): VariablePointerValue
	return { kind = "VariablePointer", value = name, contextIndex = contextIndex } :: any
end

function Objects.newVoid(): Void
	return { kind = "Void" } :: any
end

function Objects.newTag(text: string): Tag
	return { kind = "Tag", text = text } :: any
end

-- Values -------------------------------------------------------------------

-- In the order in which types take over in an operation: the operands of
-- `1 + 2.5` both become floats.
local VALUE_RANK: { [string]: number } = {
	Bool = -1,
	Int = 0,
	Float = 1,
	List = 2,
	String = 3,
	DivertTarget = 4,
	VariablePointer = 5,
}
Objects.VALUE_RANK = VALUE_RANK

function Objects.isValue(object: Object): boolean
	return VALUE_RANK[object.kind] ~= nil
end

-- The text of a value as it is printed in the story.
function Objects.valueToString(value: Value): string
	if value.kind == "String" or value.kind == "VariablePointer" then
		return value.value
	elseif value.kind == "Int" then
		return Numbers.formatInt(value.value)
	elseif value.kind == "Float" then
		return Numbers.formatFloat(value.value)
	end
	return tostring(value.value)
end

function Objects.isTruthy(value: Value): boolean
	if value.kind == "Bool" then
		return value.value
	elseif value.kind == "Int" or value.kind == "Float" then
		return value.value ~= 0
	elseif value.kind == "String" then
		return value.value ~= ""
	elseif value.kind == "List" then
		return value.value.Count > 0
	elseif value.kind == "DivertTarget" then
		error("Shouldn't be checking the truthiness of a divert target", 0)
	end
	error("Shouldn't be checking the truthiness of a variable pointer", 0)
end

-- Converts a value to the type of another operand. Only conversions to a type
-- of higher rank are needed.
function Objects.cast(value: Value, kind: string): Value
	if value.kind == kind then
		return value
	elseif value.kind == "Bool" then
		if kind == "Int" then
			return Objects.newInt(if value.value then 1 else 0)
		elseif kind == "Float" then
			return Objects.newFloat(if value.value then 1 else 0)
		elseif kind == "String" then
			return Objects.newString(Objects.valueToString(value))
		end
	elseif value.kind == "Int" then
		if kind == "Float" then
			return Objects.newFloat(Numbers.toFloat(value.value))
		elseif kind == "String" then
			return Objects.newString(Objects.valueToString(value))
		end
	elseif value.kind == "Float" then
		if kind == "String" then
			return Objects.newString(Objects.valueToString(value))
		end
	elseif value.kind == "List" then
		if kind == "String" then
			local max = value.value.maxItem
			return Objects.newString(if max then max.fullName else "")
		end
	end
	-- Booleans are capitalised in this message of the official runtime.
	local text = if value.kind == "Bool"
		then (if value.value then "True" else "False")
		else Objects.valueToString(value)
	return StoryException.throw(`Can't cast {text} from {value.kind} to {kind}`)
end

-- Keeps the origins of a list variable when an empty list is assigned to it, so
-- that LIST_ALL still knows which LIST it was declared with.
function Objects.prepareForAssignment(oldValue: Object?, newValue: Object): Object
	if
		oldValue ~= nil
		and oldValue.kind == "List"
		and newValue.kind == "List"
		and newValue.value.Count == 0
	then
		local copy = Objects.newList(newValue.value)
		copy.value:SetInitialOriginNames(oldValue.value.originNames)
		return copy
	end
	return newValue
end

-- Containers ---------------------------------------------------------------

function Objects.hasValidName(container: Container): boolean
	return container.name ~= nil and container.name ~= ""
end

function Objects.addNamedContent(container: Container, child: Container)
	child.parent = container
	OrderedMap.set(container.namedContent, child.name :: string, child)
end

function Objects.addContent(container: Container, child: Object)
	if child.parent ~= nil then
		error("content is already in a container", 0)
	end
	table.insert(container.content, child)
	child.parent = container
	if child.kind == "Container" and Objects.hasValidName(child) then
		Objects.addNamedContent(container, child)
	end
end

-- The named content that is not part of the ordered content.
function Objects.namedOnlyContent(container: Container): OrderedMap.OrderedMap<string, Container>
	local named = OrderedMap.copy(container.namedContent)
	for _, child in container.content do
		if child.kind == "Container" and Objects.hasValidName(child) then
			OrderedMap.remove(named, child.name :: string)
		end
	end
	return named
end

-- Paths --------------------------------------------------------------------

function Objects.indexInParent(parent: Container, child: Object): number
	return (table.find(parent.content, child) or 0) - 1
end

-- The official runtime compares objects to find the index of one, and diverts
-- with the same target are equal there. So the path of a divert is that of the
-- first equal one, which can be seen in saved states.
local function indexInPath(parent: Container, child: Object): number
	if child.kind == "Divert" then
		local path = Objects.divertTargetPath(child)
		for i, other in parent.content do
			if rawequal(other, child) then
				break
			elseif
				other.kind == "Divert" and other.variableDivertName == child.variableDivertName
			then
				local otherPath = Objects.divertTargetPath(other)
				if path == otherPath or (path and otherPath and Path.equals(path, otherPath)) then
					return i - 1
				end
			end
		end
	end
	return Objects.indexInParent(parent, child)
end

function Objects.path(object: Object): Path
	local cached = object.cachedPath
	if cached then
		return cached
	end

	local path: Path
	local parent = object.parent
	if parent == nil then
		path = Path.new({})
	elseif object.kind == "Container" and Objects.hasValidName(object) then
		path = Path.appendComponent(Objects.path(parent), object.name :: string)
	else
		path = Path.appendComponent(Objects.path(parent), indexInPath(parent, object))
	end
	object.cachedPath = path
	return path
end

function Objects.rootContainer(object: Object): Container
	local ancestor: any = object
	while ancestor.parent do
		ancestor = ancestor.parent
	end
	return ancestor
end

local function childAt(container: Container, component: Path.Component): Object?
	if type(component) == "number" then
		return container.content[component + 1]
	elseif component == Path.PARENT then
		return container.parent
	end
	return container.namedContent.values[component]
end

-- Looks up content by its path, or by the first `length` components of it. If
-- part of the path does not exist, because the story has changed since a state
-- was saved for example, the result is the closest ancestor that does, and the
-- second value is true.
function Objects.contentAtPath(container: Container, path: Path, length: number?): (Object, boolean)
	local count = length or #path.components
	local current: Object = container
	for i = 1, count do
		if current.kind ~= "Container" then
			return current, true
		end
		local found = childAt(current, path.components[i])
		if found == nil or (i < count and found.kind ~= "Container") then
			return current, true
		end
		current = found
	end
	return current, false
end

function Objects.resolvePath(object: Object, path: Path): (Object, boolean)
	if not path.isRelative then
		return Objects.contentAtPath(Objects.rootContainer(object), path)
	elseif object.kind == "Container" then
		return Objects.contentAtPath(object, path)
	end
	-- The first component is "^", which is the container of the object.
	return Objects.contentAtPath(object.parent :: Container, Path.tail(path))
end

local function toRelative(object: Object, globalPath: Path): Path
	local ownPath = Objects.path(object)
	local own, other = ownPath.components, globalPath.components
	local shared = 0
	while shared < math.min(#own, #other) and own[shared + 1] == other[shared + 1] do
		shared += 1
	end
	if shared == 0 then
		return globalPath
	end

	local components: { Path.Component } = {}
	for _ = 1, #own - shared do
		table.insert(components, Path.PARENT)
	end
	table.move(other, shared + 1, #other, #components + 1, components)
	return Path.new(components, true)
end

-- The shorter of the relative and the global text for a path.
function Objects.compactPathString(object: Object, path: Path): string
	local relativeText, globalText
	if path.isRelative then
		relativeText = path.componentsString
		globalText = Path.append(Objects.path(object), path).componentsString
	else
		relativeText = toRelative(object, path).componentsString
		globalText = path.componentsString
	end
	return if Text.utf16Length(relativeText) < Text.utf16Length(globalText)
		then relativeText
		else globalText
end

-- Pointers -----------------------------------------------------------------

local NULL_POINTER: Pointer = table.freeze({ container = nil :: Container?, index = -1 })
Objects.NULL_POINTER = NULL_POINTER

function Objects.startOf(container: Container?): Pointer
	return { container = container, index = 0 }
end

function Objects.resolvePointer(pointer: Pointer): Object?
	local container = pointer.container
	if container == nil or pointer.index < 0 or #container.content == 0 then
		return container
	end
	return container.content[pointer.index + 1]
end

function Objects.pointerPath(pointer: Pointer): Path?
	local container = pointer.container
	if container == nil then
		return nil
	elseif pointer.index >= 0 then
		return Path.appendComponent(Objects.path(container), pointer.index)
	end
	return Objects.path(container)
end

-- Diverts and choice points ------------------------------------------------

-- Where a divert with a fixed target goes.
function Objects.divertTargetPointer(divert: Divert): Pointer
	local cached = divert.targetPointer
	if cached and cached.container then
		return cached
	end
	local path = divert.targetPath :: Path
	local target = Objects.resolvePath(divert, path)
	local index = Path.last(path)
	local pointer: Pointer
	if type(index) == "number" then
		pointer = { container = target.parent, index = index }
	else
		pointer = Objects.startOf(if target.kind == "Container" then target else nil)
	end
	divert.targetPointer = pointer
	return pointer
end

-- Relative paths are replaced by global ones the first time they are needed.
function Objects.divertTargetPath(divert: Divert): Path?
	local path = divert.targetPath
	if path and path.isRelative then
		local target = Objects.resolvePointer(Objects.divertTargetPointer(divert))
		if target then
			path = Objects.path(target)
			divert.targetPath = path
		end
	end
	return path
end

function Objects.divertTargetPathString(divert: Divert): string?
	local path = Objects.divertTargetPath(divert)
	return if path then Objects.compactPathString(divert, path) else nil
end

function Objects.choiceTarget(choicePoint: ChoicePoint): Container?
	local target = Objects.resolvePath(choicePoint, choicePoint.pathOnChoice)
	return if target.kind == "Container" then target else nil
end

function Objects.choicePath(choicePoint: ChoicePoint): Path
	if choicePoint.pathOnChoice.isRelative then
		local target = Objects.choiceTarget(choicePoint)
		if target then
			choicePoint.pathOnChoice = Objects.path(target)
		end
	end
	return choicePoint.pathOnChoice
end

-- Text for messages and debugging ------------------------------------------

function Objects.location(obj: Object?): SourceLocation?
	while obj do
		if obj.source then
			return obj.source
		end
		obj = obj.parent
	end
	return nil
end

local function targetLine(obj: Object, path: Path): number?
	local target = Objects.contentAtPath(Objects.rootContainer(obj), path)
	local location = Objects.location(target)
	return if location then location.line else nil
end

function Objects.describe(object: Object): string
	if object.kind == "DivertTarget" then
		return `DivertTargetValue({object.value})`
	elseif object.kind == "VariablePointer" then
		return `VariablePointerValue({object.value})`
	elseif Objects.isValue(object) then
		return Objects.valueToString(object :: any)
	elseif object.kind == "Void" then
		-- The name that the official runtime shows
		return "Ink.Runtime.Void"
	elseif object.kind == "Divert" then
		if object.variableDivertName then
			return `Divert(variable: {object.variableDivertName})`
		end
		local path = Objects.divertTargetPath(object)
		if path == nil then
			return "Divert(null)"
		end
		local condition = if object.isConditional then "?" else ""
		local stack = if not object.pushesToStack
			then ""
			elseif object.stackPushType == Objects.PushPopType.Function then " function"
			else " tunnel"
		local line = targetLine(object, path)
		local target = if line then `line {line}` else tostring(path)
		return `Divert{condition}{stack} -> {Objects.divertTargetPathString(object)} ({target})`
	elseif object.kind == "ChoicePoint" then
		local path = Objects.choicePath(object)
		local line = targetLine(object, path)
		return if line then `Choice: ->  line {line}({path})` else `Choice: -> {path}`
	elseif object.kind == "ControlCommand" then
		return object.command
	elseif object.kind == "NativeFunctionCall" then
		return `Native '{object.name}'`
	elseif object.kind == "VariableAssignment" then
		return `VarAssign to {object.variableName}`
	elseif object.kind == "VariableReference" then
		if object.name then
			return `var({object.name})`
		end
		return `read_count({Objects.compactPathString(object, object.pathForCount :: Path)})`
	elseif object.kind == "Tag" then
		return `# {object.text}`
	end
	return object.kind
end

-- An outline of a container, with an arrow at `pointedObject`.
function Objects.describeHierarchy(container: Container, pointedObject: Object?): string
	local parts: { string } = {}

	local function write(current: Container, indentation: number)
		local outer = string.rep("    ", indentation)
		local inner = string.rep("    ", indentation + 1)
		table.insert(parts, outer .. "[")
		if Objects.hasValidName(current) then
			table.insert(parts, ` ({current.name})`)
		end
		if rawequal(current, pointedObject) then
			table.insert(parts, "  <---")
		end
		table.insert(parts, "\n")

		for i, child in current.content do
			if child.kind == "Container" then
				write(child, indentation + 1)
			elseif child.kind == "String" then
				local text = string.gsub(child.value, "\n", "\\n")
				table.insert(parts, `{inner}"{text}"`)
			else
				table.insert(parts, inner .. Objects.describe(child))
			end
			if i ~= #current.content then
				table.insert(parts, ",")
			end
			if child.kind ~= "Container" and rawequal(child, pointedObject) then
				table.insert(parts, "  <---")
			end
			table.insert(parts, "\n")
		end

		local named = Objects.namedOnlyContent(current)
		if #named.keys > 0 then
			table.insert(parts, inner .. "-- named: --\n")
			for _, name in named.keys do
				write(named.values[name], indentation + 1)
				table.insert(parts, "\n")
			end
		end
		table.insert(parts, outer .. "]")
	end

	write(container, 0)
	return table.concat(parts)
end

return Objects
