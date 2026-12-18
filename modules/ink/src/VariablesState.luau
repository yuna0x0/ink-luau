--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The global variables of a story. Games use the proxy table in `proxy`, which
-- reads and writes variables by name.

local CallStack = require("./CallStack")
local HostValues = require("./HostValues")
local ListDefinitions = require("./ListDefinitions")
local Objects = require("./Objects")
local OrderedMap = require("./OrderedMap")
local Serialisation = require("./Serialisation")
local SimpleJson = require("./SimpleJson")
local StatePatch = require("./StatePatch")

type Object = Objects.Object
export type Variables = OrderedMap.OrderedMap<string, Object>

export type ListDefinitions = ListDefinitions.ListDefinitions

export type VariablesState = {
	globals: Variables,
	-- The values after the declarations in the ink have run. Missing until then.
	defaults: Variables?,
	callStack: CallStack.CallStack,
	listDefinitions: ListDefinitions.ListDefinitions,
	patch: StatePatch.StatePatch?,
	-- While the story is running, the names of changed variables are collected
	-- here, and reported afterwards.
	batchedChanges: OrderedMap.OrderedMap<string, boolean>?,
	onVariableChanged: ((name: string, value: Object) -> ())?,
	throwStoryError: (message: string) -> never,
	proxy: { [string]: any },
}

local VariablesState = {}

local function newProxy(state: VariablesState): { [string]: any }
	return setmetatable({}, {
		__index = function(_: any, name: string): any
			local value = VariablesState.get(state, name)
			return if value and Objects.isValue(value) then HostValues.toHost(value :: any) else nil
		end,
		__newindex = function(_: any, name: string, value: any)
			VariablesState.setFromHost(state, name, value)
		end,
		-- `for name, value in story.variablesState do`
		__iter = function(proxy: any)
			local position = 0
			return function(): (string?, any)
				position += 1
				local name = state.globals.keys[position]
				if name == nil then
					return nil, nil
				end
				return name, proxy[name]
			end
		end,
		__metatable = "The metatable is locked",
	}) :: any
end

function VariablesState.new(
	callStack: CallStack.CallStack,
	listDefinitions: ListDefinitions.ListDefinitions,
	throwStoryError: (message: string) -> never
): VariablesState
	local state: VariablesState = {
		globals = OrderedMap.new() :: any,
		defaults = nil,
		callStack = callStack,
		listDefinitions = listDefinitions,
		patch = nil,
		batchedChanges = nil,
		onVariableChanged = nil,
		throwStoryError = throwStoryError,
		proxy = {},
	}
	state.proxy = newProxy(state)
	return state
end

-- Access from the game -----------------------------------------------------

function VariablesState.get(state: VariablesState, name: string): Object?
	local patch = state.patch
	if patch and patch.globals.values[name] ~= nil then
		return patch.globals.values[name]
	end
	local value = state.globals.values[name]
	if value == nil and state.defaults then
		-- The variable may have been added to the ink after the state was saved.
		return state.defaults.values[name]
	end
	return value
end

function VariablesState.setFromHost(state: VariablesState, name: string, value: any)
	if state.defaults == nil or state.defaults.values[name] == nil then
		state.throwStoryError(
			`Cannot assign to a variable ({name}) that hasn't been declared in the story`
		)
	end
	-- A whole number assigned to a variable that holds a float stays a float.
	local current = VariablesState.get(state, name)
	local converted = HostValues.fromHost(value, current ~= nil and current.kind == "Float")
	if converted == nil then
		if value == nil then
			error("Cannot pass nil to VariableState", 3)
		end
		error(`Invalid value passed to VariableState: {value}`, 3)
	end
	VariablesState.setGlobal(state, name, converted)
end

-- Observation --------------------------------------------------------------

function VariablesState.startObservation(state: VariablesState)
	state.batchedChanges = OrderedMap.new() :: any
end

-- Returns the variables that changed since `startObservation`.
function VariablesState.completeObservation(state: VariablesState): Variables
	local changed: Variables = OrderedMap.new() :: any
	if state.batchedChanges then
		for _, name in state.batchedChanges.keys do
			OrderedMap.set(changed, name, state.globals.values[name])
		end
	end
	-- There can still be a patch when a background save is in progress.
	local patch = state.patch
	if patch then
		for _, name in patch.changedVariables.keys do
			local value = patch.globals.values[name]
			if value ~= nil then
				OrderedMap.set(changed, name, value)
			end
		end
	end
	state.batchedChanges = nil
	return changed
end

function VariablesState.notifyObservers(state: VariablesState, changed: Variables)
	for _, name in changed.keys do
		if state.onVariableChanged then
			state.onVariableChanged(name, changed.values[name])
		end
	end
end

-- State --------------------------------------------------------------------

function VariablesState.applyPatch(state: VariablesState)
	local patch = state.patch
	if patch == nil then
		return
	end
	for _, name in patch.globals.keys do
		OrderedMap.set(state.globals, name, patch.globals.values[name])
	end
	if state.batchedChanges then
		for _, name in patch.changedVariables.keys do
			OrderedMap.set(state.batchedChanges, name, true)
		end
	end
	state.patch = nil
end

function VariablesState.snapshotDefaults(state: VariablesState)
	state.defaults = OrderedMap.copy(state.globals)
end

-- The globals of a saved state. Variables that it does not have get their
-- default value, and ones that are not declared in the story are ignored.
function VariablesState.read(state: VariablesState, json: SimpleJson.JsonObject): Variables
	local globals: Variables = OrderedMap.new() :: any
	local savedValues = SimpleJson.expect(json, "object", "variablesState").values
	if state.defaults then
		for _, name in state.defaults.keys do
			local value = state.defaults.values[name]
			if savedValues[name] ~= nil then
				value = Serialisation.readObject(savedValues[name])
				if not Objects.isValue(value) then
					error(`expected {name} to be a value`, 0)
				end
			end
			OrderedMap.set(globals, name, value)
		end
	end
	return globals
end

local function isEqual(left: Object, right: Object): boolean
	if left.kind == "List" and right.kind == "List" then
		return left.value:Equals(right.value)
	elseif left.kind == "DivertTarget" and right.kind == "DivertTarget" then
		return left.value.componentsString == right.value.componentsString
			and left.value.isRelative == right.value.isRelative
	end
	return left.kind == right.kind and (left :: any).value == (right :: any).value
end

-- Variables that still have their default value are left out.
function VariablesState.write(writer: SimpleJson.Writer, state: VariablesState)
	SimpleJson.objectStart(writer)
	for _, name in state.globals.keys do
		local value = state.globals.values[name]
		local default = if state.defaults then state.defaults.values[name] else nil
		if default == nil or not isEqual(value, default) then
			SimpleJson.property(writer, name)
			Serialisation.writeObject(writer, value)
		end
	end
	SimpleJson.objectEnd(writer)
end

-- Access from the story ----------------------------------------------------

function VariablesState.globalExists(state: VariablesState, name: string): boolean
	return state.globals.values[name] ~= nil
		or (state.defaults ~= nil and state.defaults.values[name] ~= nil)
end

local function getRaw(state: VariablesState, name: string, contextIndex: number): Object?
	if contextIndex <= 0 then
		local value = VariablesState.get(state, name)
		if value ~= nil then
			return value
		end
		local listItem = state.listDefinitions:findSingleItemList(name)
		if listItem then
			return listItem
		end
	end
	return CallStack.getTemporary(state.callStack, name, contextIndex)
end

-- The value of a global or temporary variable, following pointers.
function VariablesState.getVariable(
	state: VariablesState,
	name: string,
	contextIndex: number?
): Object?
	local value = getRaw(state, name, contextIndex or -1)
	if value ~= nil and value.kind == "VariablePointer" then
		return VariablesState.getVariable(state, value.value, value.contextIndex)
	end
	return value
end

-- A pointer that only has a name is resolved to the exact variable: a global,
-- or a temporary in a certain element of the call stack. When that variable is
-- a pointer itself, as in nested calls with `ref` parameters, the result is its
-- target, so that there are no chains of pointers.
local function resolvePointer(
	state: VariablesState,
	pointer: Objects.VariablePointerValue
): Objects.VariablePointerValue
	local contextIndex = pointer.contextIndex
	if contextIndex == -1 then
		contextIndex = if VariablesState.globalExists(state, pointer.value)
			then 0
			else #CallStack.elements(state.callStack) - 1
	end
	local target = getRaw(state, pointer.value, contextIndex)
	if target ~= nil and target.kind == "VariablePointer" then
		return target
	end
	return Objects.newVariablePointer(pointer.value, contextIndex)
end

function VariablesState.assign(
	state: VariablesState,
	assignment: Objects.VariableAssignment,
	value: Object
)
	local name = assignment.variableName
	local contextIndex = -1
	local isGlobal: boolean

	if assignment.isNewDeclaration then
		isGlobal = assignment.isGlobal
		if value.kind == "VariablePointer" then
			value = resolvePointer(state, value)
		end
	else
		isGlobal = VariablesState.globalExists(state, name)
		-- Assigning to a pointer assigns to the variable it points to.
		while true do
			local existing = getRaw(state, name, contextIndex)
			if existing == nil or existing.kind ~= "VariablePointer" then
				break
			end
			name = existing.value
			contextIndex = existing.contextIndex
			isGlobal = contextIndex == 0
		end
	end

	if isGlobal then
		VariablesState.setGlobal(state, name, value)
	else
		CallStack.setTemporary(
			state.callStack,
			name,
			value,
			assignment.isNewDeclaration,
			contextIndex
		)
	end
end

function VariablesState.setGlobal(state: VariablesState, name: string, value: Object)
	local patch = state.patch
	local oldValue = if patch then patch.globals.values[name] else nil
	if oldValue == nil then
		oldValue = state.globals.values[name]
	end

	local newValue = Objects.prepareForAssignment(oldValue, value)
	if patch then
		OrderedMap.set(patch.globals, name, newValue)
	else
		OrderedMap.set(state.globals, name, newValue)
	end

	if state.onVariableChanged and not rawequal(newValue, oldValue) then
		if state.batchedChanges then
			OrderedMap.set(
				if patch then patch.changedVariables else state.batchedChanges,
				name,
				true
			)
		else
			state.onVariableChanged(name, newValue)
		end
	end
end

return VariablesState
