--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Converts between story objects and the JSON of compiled stories and saved
-- states. The format is described in ink's ink_JSON_runtime_format.md.

local InkList = require("./InkList")
local ListDefinition = require("./ListDefinition")
local NativeFunctions = require("./NativeFunctions")
local Objects = require("./Objects")
local OrderedMap = require("./OrderedMap")
local Path = require("./Path")
local SimpleJson = require("./SimpleJson")

type Object = Objects.Object
type Container = Objects.Container
type JsonObject = SimpleJson.JsonObject
type Writer = SimpleJson.Writer

local PushPopType = Objects.PushPopType

local COMMAND_TEXT: { [string]: string } = {
	EvalStart = "ev",
	EvalOutput = "out",
	EvalEnd = "/ev",
	Duplicate = "du",
	PopEvaluatedValue = "pop",
	PopFunction = "~ret",
	PopTunnel = "->->",
	BeginString = "str",
	EndString = "/str",
	NoOp = "nop",
	ChoiceCount = "choiceCnt",
	Turns = "turn",
	TurnsSince = "turns",
	ReadCount = "readc",
	Random = "rnd",
	SeedRandom = "srnd",
	VisitIndex = "visit",
	SequenceShuffleIndex = "seq",
	StartThread = "thread",
	Done = "done",
	End = "end",
	ListFromInt = "listInt",
	ListRange = "range",
	ListRandom = "lrnd",
	BeginTag = "#",
	EndTag = "/#",
}

local COMMAND_BY_TEXT: { [string]: string } = {}
for command, text in COMMAND_TEXT do
	COMMAND_BY_TEXT[text] = command
end

local Serialisation = {}

-- Reading ------------------------------------------------------------------

local readObject: (token: any) -> Object

function Serialisation.readObjects(array: { any }, count: number?): { Object }
	local objects: { Object } = {}
	for i = 1, count or #SimpleJson.expect(array, "array", "a list of objects") do
		table.insert(objects, readObject(array[i]))
	end
	return objects
end

function Serialisation.readObjectMap(object: JsonObject): OrderedMap.OrderedMap<string, Object>
	local map: OrderedMap.OrderedMap<string, Object> = OrderedMap.new() :: any
	for _, key in SimpleJson.expect(object, "object", "a map of values").keys do
		local value = readObject(object.values[key])
		if not Objects.isValue(value) then
			error(`expected {key} to be a value`, 0)
		end
		OrderedMap.set(map, key, value)
	end
	return map
end

local function readContainer(array: { any }): Container
	local container = Objects.newContainer()
	-- The last element holds named content and flags, or is null.
	for _, child in Serialisation.readObjects(array, #array - 1) do
		Objects.addContent(container, child)
	end

	local terminator = array[#array]
	if SimpleJson.isObject(terminator) then
		for _, key in terminator.keys do
			local value = terminator.values[key]
			if key == "#f" then
				container.visitsShouldBeCounted = bit32.btest(value, 1)
				container.turnIndexShouldBeCounted = bit32.btest(value, 2)
				container.countingAtStartOnly = bit32.btest(value, 4)
			elseif key == "#n" then
				container.name = value
			else
				local child = readObject(value)
				if child.kind == "Container" then
					child.name = key
					Objects.addNamedContent(container, child)
				end
			end
		end
	end
	return container
end

local function readText(text: string): Object
	local first = string.sub(text, 1, 1)
	if first == "^" then
		return Objects.newString(string.sub(text, 2))
	elseif text == "\n" then
		return Objects.newString("\n")
	elseif text == "<>" then
		return { kind = "Glue" } :: any
	end

	local command = COMMAND_BY_TEXT[text]
	if command then
		return { kind = "ControlCommand", command = command } :: any
	end

	-- "^" is taken by strings, so list intersection has another name.
	local functionName = if text == "L^" then "^" else text
	if NativeFunctions.exists(functionName) then
		return { kind = "NativeFunctionCall", name = functionName } :: any
	elseif text == "void" then
		return Objects.newVoid()
	end
	error(`Failed to convert token to runtime object: {text}`, 0)
end

local DIVERT_KEYS = {
	{ key = "->", pushes = false, stack = PushPopType.Function, external = false },
	{ key = "f()", pushes = true, stack = PushPopType.Function, external = false },
	{ key = "->t->", pushes = true, stack = PushPopType.Tunnel, external = false },
	{ key = "x()", pushes = false, stack = PushPopType.Function, external = true },
}

local function readDivert(values: { [string]: any }): Object?
	for _, form in DIVERT_KEYS do
		local target = values[form.key]
		if target ~= nil then
			local isVariable = values["var"] ~= nil
			return {
				kind = "Divert",
				targetPath = if isVariable then nil else Path.parse(target),
				variableDivertName = if isVariable then target else nil,
				pushesToStack = form.pushes,
				stackPushType = form.stack,
				isExternal = form.external,
				externalArgs = if form.external then values["exArgs"] or 0 else 0,
				isConditional = values["c"] ~= nil,
			} :: any
		end
	end
	return nil
end

local function readList(values: { [string]: any }): Object
	local list = InkList.new()
	if values["origins"] ~= nil then
		list:SetInitialOriginNames(values["origins"])
	end
	local items: JsonObject = values["list"]
	for _, fullName in items.keys do
		local parts = string.split(fullName, ".")
		InkList.insert(list, ListDefinition.newItem(parts[1], parts[2], items.values[fullName]))
	end
	return Objects.newList(list)
end

function readObject(token: any): Object
	if type(token) == "number" then
		return Objects.newInt(token)
	elseif type(token) == "boolean" then
		return Objects.newBool(token)
	elseif type(token) == "string" then
		return readText(token)
	elseif SimpleJson.isArray(token) then
		return readContainer(token)
	elseif not SimpleJson.isObject(token) then
		if token.float ~= nil then
			return Objects.newFloat(token.float)
		end
		error("Failed to convert token to runtime object: null", 0)
	end

	local values = (token :: JsonObject).values
	if values["^->"] ~= nil then
		return Objects.newDivertTarget(Path.parse(values["^->"]))
	elseif values["^var"] ~= nil then
		return Objects.newVariablePointer(values["^var"], values["ci"] or -1)
	end

	local divert = readDivert(values)
	if divert then
		return divert
	end

	if values["*"] ~= nil then
		local flags = values["flg"] or 16
		return {
			kind = "ChoicePoint",
			pathOnChoice = Path.parse(values["*"]),
			hasCondition = bit32.btest(flags, 1),
			hasStartContent = bit32.btest(flags, 2),
			hasChoiceOnlyContent = bit32.btest(flags, 4),
			isInvisibleDefault = bit32.btest(flags, 8),
			onceOnly = bit32.btest(flags, 16),
		} :: any
	elseif values["VAR?"] ~= nil then
		return { kind = "VariableReference", name = values["VAR?"] } :: any
	elseif values["CNT?"] ~= nil then
		return { kind = "VariableReference", pathForCount = Path.parse(values["CNT?"]) } :: any
	elseif values["VAR="] ~= nil or values["temp="] ~= nil then
		return {
			kind = "VariableAssignment",
			variableName = values["VAR="] or values["temp="],
			isNewDeclaration = values["re"] == nil,
			isGlobal = values["VAR="] ~= nil,
		} :: any
	elseif values["#"] ~= nil then
		return Objects.newTag(values["#"])
	elseif values["list"] ~= nil then
		return readList(values)
	end
	error("Failed to convert token to runtime object", 0)
end
Serialisation.readObject = readObject

-- Writing ------------------------------------------------------------------

local writeObject: (writer: Writer, object: Object) -> ()

function Serialisation.writeObjects(writer: Writer, objects: { Object })
	SimpleJson.arrayStart(writer)
	for _, object in objects do
		writeObject(writer, object)
	end
	SimpleJson.arrayEnd(writer)
end

function Serialisation.writeObjectMap(writer: Writer, map: OrderedMap.OrderedMap<string, Object>)
	SimpleJson.objectStart(writer)
	for _, key in map.keys do
		SimpleJson.property(writer, key)
		writeObject(writer, map.values[key])
	end
	SimpleJson.objectEnd(writer)
end

function Serialisation.writeIntMap(writer: Writer, map: OrderedMap.OrderedMap<string, number>)
	SimpleJson.objectStart(writer)
	for _, key in map.keys do
		SimpleJson.property(writer, key)
		SimpleJson.writeInt(writer, map.values[key])
	end
	SimpleJson.objectEnd(writer)
end

function Serialisation.writeContainer(writer: Writer, container: Container, withoutName: boolean?)
	SimpleJson.arrayStart(writer)
	for _, child in container.content do
		writeObject(writer, child)
	end

	local named = Objects.namedOnlyContent(container)
	local flags = 0
	if container.visitsShouldBeCounted then
		flags += 1
	end
	if container.turnIndexShouldBeCounted then
		flags += 2
	end
	-- On its own this flag has no effect, so it is left out.
	if container.countingAtStartOnly and flags > 0 then
		flags += 4
	end
	local hasName = container.name ~= nil and not withoutName

	if #named.keys > 0 or flags > 0 or hasName then
		SimpleJson.objectStart(writer)
		for _, name in named.keys do
			SimpleJson.property(writer, name)
			Serialisation.writeContainer(writer, named.values[name], true)
		end
		if flags > 0 then
			SimpleJson.property(writer, "#f")
			SimpleJson.writeInt(writer, flags)
		end
		if hasName then
			SimpleJson.property(writer, "#n")
			SimpleJson.writeString(writer, container.name :: string)
		end
		SimpleJson.objectEnd(writer)
	else
		SimpleJson.writeNull(writer)
	end
	SimpleJson.arrayEnd(writer)
end

local function writeList(writer: Writer, list: InkList.InkList)
	SimpleJson.objectStart(writer)
	SimpleJson.property(writer, "list")
	SimpleJson.objectStart(writer)
	for _, item in list :: any do
		SimpleJson.property(writer, item.fullName)
		SimpleJson.writeInt(writer, item.value)
	end
	SimpleJson.objectEnd(writer)

	local originNames = list.originNames
	if list.Count == 0 and originNames and #originNames > 0 then
		SimpleJson.property(writer, "origins")
		SimpleJson.arrayStart(writer)
		for _, name in originNames do
			SimpleJson.writeString(writer, name)
		end
		SimpleJson.arrayEnd(writer)
	end
	SimpleJson.objectEnd(writer)
end

local function writeDivert(writer: Writer, divert: Objects.Divert)
	local key = "->"
	if divert.isExternal then
		key = "x()"
	elseif divert.pushesToStack then
		key = if divert.stackPushType == PushPopType.Function then "f()" else "->t->"
	end

	SimpleJson.objectStart(writer)
	SimpleJson.property(writer, key)
	SimpleJson.writeString(
		writer,
		divert.variableDivertName or Objects.divertTargetPathString(divert) :: string
	)
	if divert.variableDivertName then
		SimpleJson.property(writer, "var")
		SimpleJson.writeBool(writer, true)
	end
	if divert.isConditional then
		SimpleJson.property(writer, "c")
		SimpleJson.writeBool(writer, true)
	end
	if divert.externalArgs > 0 then
		SimpleJson.property(writer, "exArgs")
		SimpleJson.writeInt(writer, divert.externalArgs)
	end
	SimpleJson.objectEnd(writer)
end

local function choicePointFlags(choicePoint: Objects.ChoicePoint): number
	return (if choicePoint.hasCondition then 1 else 0)
		+ (if choicePoint.hasStartContent then 2 else 0)
		+ (if choicePoint.hasChoiceOnlyContent then 4 else 0)
		+ (if choicePoint.isInvisibleDefault then 8 else 0)
		+ (if choicePoint.onceOnly then 16 else 0)
end

function writeObject(writer: Writer, object: Object)
	if object.kind == "Container" then
		Serialisation.writeContainer(writer, object)
	elseif object.kind == "Divert" then
		writeDivert(writer, object)
	elseif object.kind == "ChoicePoint" then
		SimpleJson.objectStart(writer)
		SimpleJson.property(writer, "*")
		SimpleJson.writeString(
			writer,
			Objects.compactPathString(object, Objects.choicePath(object))
		)
		SimpleJson.property(writer, "flg")
		SimpleJson.writeInt(writer, choicePointFlags(object))
		SimpleJson.objectEnd(writer)
	elseif object.kind == "Bool" then
		SimpleJson.writeBool(writer, object.value)
	elseif object.kind == "Int" then
		SimpleJson.writeInt(writer, object.value)
	elseif object.kind == "Float" then
		SimpleJson.writeFloat(writer, object.value)
	elseif object.kind == "String" then
		SimpleJson.writeString(writer, if object.isNewline then "\n" else "^" .. object.value)
	elseif object.kind == "List" then
		writeList(writer, object.value)
	elseif object.kind == "DivertTarget" then
		SimpleJson.objectStart(writer)
		SimpleJson.property(writer, "^->")
		SimpleJson.writeString(writer, object.value.componentsString)
		SimpleJson.objectEnd(writer)
	elseif object.kind == "VariablePointer" then
		SimpleJson.objectStart(writer)
		SimpleJson.property(writer, "^var")
		SimpleJson.writeString(writer, object.value)
		SimpleJson.property(writer, "ci")
		SimpleJson.writeInt(writer, object.contextIndex)
		SimpleJson.objectEnd(writer)
	elseif object.kind == "Glue" then
		SimpleJson.writeString(writer, "<>")
	elseif object.kind == "ControlCommand" then
		SimpleJson.writeString(writer, COMMAND_TEXT[object.command])
	elseif object.kind == "NativeFunctionCall" then
		SimpleJson.writeString(writer, if object.name == "^" then "L^" else object.name)
	elseif object.kind == "VariableReference" then
		SimpleJson.objectStart(writer)
		if object.pathForCount then
			SimpleJson.property(writer, "CNT?")
			SimpleJson.writeString(writer, Objects.compactPathString(object, object.pathForCount))
		else
			SimpleJson.property(writer, "VAR?")
			SimpleJson.writeString(writer, object.name :: string)
		end
		SimpleJson.objectEnd(writer)
	elseif object.kind == "VariableAssignment" then
		SimpleJson.objectStart(writer)
		SimpleJson.property(writer, if object.isGlobal then "VAR=" else "temp=")
		SimpleJson.writeString(writer, object.variableName)
		if not object.isNewDeclaration then
			SimpleJson.property(writer, "re")
			SimpleJson.writeBool(writer, true)
		end
		SimpleJson.objectEnd(writer)
	elseif object.kind == "Void" then
		SimpleJson.writeString(writer, "void")
	elseif object.kind == "Tag" then
		SimpleJson.objectStart(writer)
		SimpleJson.property(writer, "#")
		SimpleJson.writeString(writer, object.text)
		SimpleJson.objectEnd(writer)
	end
end
Serialisation.writeObject = writeObject

return Serialisation
