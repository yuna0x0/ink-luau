--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- Paths depend on the final positions of anonymous containers. Keep targets
-- as objects or source names until the weave has been flattened.
local Expression = require("./Expression")
local Parser = require("./Parser")
local Source = require("./Source")
local InkList = require("../InkList")
local NativeFunctions = require("../NativeFunctions")
local Numbers = require("../Numbers")
local Objects = require("../Objects")
local Serialisation = require("../Serialisation")

type Container = Objects.Container
type Object = Objects.Object
type Expr = Expression.Expr
type Target = Object | string
type Link =
	{ object: Object, target: Target, at: Source.Location, flow: Parser.Flow, usage: string? }
export type Context = {
	program: Parser.Program,
	flow: Parser.Flow,
	at: Source.Location,
	links: { Link },
	mixed: (Context, Container, string, boolean?) -> (),
	tag: boolean,
	depth: number,
	initializing: boolean,
	terminations: number,
}

local Emitter = {}
local add = Objects.addContent

function Emitter.container(name: string?): Container
	local c = Objects.newContainer()
	c.name = name
	return c
end

local function emit(parent: Container, token: any): Object
	local obj = Serialisation.readObject(
		if type(token) == "table" then { keys = {}, values = token } else token
	)
	add(parent, obj)
	return obj
end
Emitter.emit = emit

local function link(ctx: Context, obj: Object, target: Target, usage: string?)
	table.insert(
		ctx.links,
		{ object = obj, target = target, flow = ctx.flow, at = ctx.at, usage = usage }
	)
end
Emitter.link = link

local function jump(ctx: Context, c: Container, target: Target, conditional: boolean?)
	link(ctx, emit(c, { ["->"] = "", c = conditional }), target)
end
Emitter.jump = jump

local function variable(program: Parser.Program, flow: Parser.Flow, name: string): boolean
	return program.globals[name] or flow.temps[name] or program.root.temps[name] or false
end

local function flatten(c: Container)
	local content: { Object } = {}
	for _, obj in c.content do
		if obj.kind == "Container" then
			flatten(obj)
			if not obj.name and #obj.namedContent.keys == 0 then
				for _, nested in obj.content do
					nested.parent = c
					if not nested.source then
						nested.source = obj.source
					end
					table.insert(content, nested)
				end
				continue
			end
		end
		table.insert(content, obj)
	end
	for _, child in Objects.namedOnlyContent(c).values do
		flatten(child)
	end
	c.content = content
end

function Emitter.resolve(ctx: Context)
	flatten(ctx.program.root.container)
	for _, reference in ctx.links do
		local obj = reference.object
		local target = reference.target
		local at = reference.at
		if type(target) == "string" then
			local name = target
			if obj.kind == "VariableReference" then
				if ctx.program.ambiguous[name] then
					Source.fail(at, `Ambiguous list item '{name}'`)
				end
				if variable(ctx.program, reference.flow, name) or ctx.program.items[name] then
					continue
				end
			end
			local dest, flow = Parser.resolve(reference.flow, name)
			if not dest then
				local kind = if obj.kind == "VariableReference" then "variable" else "target"
				Source.fail(at, `Unresolved {kind} '{name}'`)
				return
			end
			if obj.kind == "DivertTarget" and flow then
				for _, param in flow.parameters do
					if param.ref then
						Source.fail(at, `Cannot store a target with ref arguments '{name}'`)
					end
				end
			end
			target = dest
		end
		local targetObject = target :: Object
		local path = Objects.path(targetObject)
		if obj.kind == "Divert" then
			obj.targetPath = path
		elseif obj.kind == "ChoicePoint" then
			obj.pathOnChoice = path
		elseif obj.kind == "VariableReference" then
			obj.name = nil
			obj.pathForCount = path
			if targetObject.kind == "Container" then
				targetObject.visitsShouldBeCounted = true
			end
		elseif obj.kind == "DivertTarget" then
			obj.value = path
			if reference.usage and targetObject.kind == "Container" then
				targetObject.turnIndexShouldBeCounted = true
				if reference.usage ~= "TURNS_SINCE" then
					targetObject.visitsShouldBeCounted = true
				end
			end
		end
	end
end

local commands: { [string]: { token: string, arity: number } } = {
	CHOICE_COUNT = { token = "choiceCnt", arity = 0 },
	TURNS = { token = "turn", arity = 0 },
	TURNS_SINCE = { token = "turns", arity = 1 },
	READ_COUNT = { token = "readc", arity = 1 },
	RANDOM = { token = "rnd", arity = 2 },
	SEED_RANDOM = { token = "srnd", arity = 1 },
	LIST_RANDOM = { token = "lrnd", arity = 1 },
	LIST_RANGE = { token = "range", arity = 3 },
}
local expression: (Context, Container, Expr, string?) -> ()
local function arguments(
	ctx: Context,
	c: Container,
	name: string,
	args: { Expr },
	flow: Parser.Flow?,
	count: number?
)
	if count and count ~= #args then
		Source.fail(ctx.at, `Expected {count} arguments for '{name}', got {#args}`)
	end
	for i, arg in args do
		local param = if flow then flow.parameters[i] else nil
		if param and param.ref then
			if arg.kind ~= "variable" or not variable(ctx.program, ctx.flow, arg.name) then
				Source.fail(ctx.at, `Expected a variable for '{param.name}'`)
			end
			add(c, Objects.newVariablePointer(arg.name, -1))
		else
			if param and param.divert and arg.kind ~= "target" and arg.kind ~= "variable" then
				Source.fail(ctx.at, `Expected a divert target for '{param.name}'`)
			end
			expression(ctx, c, arg, name)
		end
	end
end

local function call(ctx: Context, c: Container, name: string, args: { Expr })
	local command = commands[name]
	local external = ctx.program.externals[name]
	if command then
		arguments(ctx, c, name, args, nil, command.arity)
		emit(c, command.token)
	elseif NativeFunctions.exists(name) then
		arguments(ctx, c, name, args, nil, NativeFunctions.parameterCount(name))
		emit(c, name)
	elseif external then
		arguments(ctx, c, name, args, nil, external)
		emit(c, { ["x()"] = name, exArgs = external })
	else
		for _, def in ctx.program.lists do
			if def.name == name then
				if #args == 0 then
					local list = InkList.new()
					list:SetInitialOriginNames({ name })
					add(c, Objects.newList(list))
				else
					add(c, Objects.newString(name))
					arguments(ctx, c, name, args, nil, 1)
					emit(c, "listInt")
				end
				return
			end
		end
		local _, flow = Parser.resolve(ctx.flow, name)
		local indirect = variable(ctx.program, ctx.flow, name)
		if not indirect and (not flow or not flow.isFunction) then
			Source.fail(ctx.at, `Unknown function '{name}'`)
		end
		arguments(ctx, c, name, args, flow, if flow then #flow.parameters else nil)
		if indirect then
			emit(c, { ["f()"] = name, var = true })
		else
			link(ctx, emit(c, { ["f()"] = "" }), name)
		end
	end
end

function expression(ctx: Context, c: Container, expr: Expr, usage: string?)
	local name = expr.name
	ctx.depth += 1
	if ctx.depth > 256 then
		Source.fail(ctx.at, "Expression is too deeply nested")
	end
	if expr.kind == "number" then
		local value = tonumber(name) :: number
		if string.find(name, ".", 1, true) then
			add(c, Objects.newFloat(Numbers.toFloat(value)))
		elseif value < -2147483648 or value > 2147483647 then
			Source.fail(ctx.at, "Integer is out of range")
		else
			add(c, Objects.newInt(value))
		end
	elseif expr.kind == "bool" then
		add(c, Objects.newBool(name == "true"))
	elseif expr.kind == "variable" then
		local constant = ctx.program.constants[name]
		if constant then
			expression(ctx, c, constant, usage)
		else
			if ctx.initializing and not ctx.program.items[name] then
				Source.fail(ctx.at, `Invalid initializer '{name}'`)
			end
			link(ctx, emit(c, { ["VAR?"] = name }), name)
		end
	elseif expr.kind == "target" then
		link(ctx, emit(c, { ["^->"] = "" }), name, usage or "value")
	elseif expr.kind == "list" then
		local list = InkList.new()
		for _, arg in expr.args do
			local item = ctx.program.items[arg.name]
			if not item or ctx.program.ambiguous[arg.name] then
				Source.fail(ctx.at, `Unknown or ambiguous list item '{arg.name}'`)
			end
			InkList.insert(list, item)
		end
		add(c, Objects.newList(list))
	elseif expr.kind == "string" then
		emit(c, "str")
		if name == "" then
			emit(c, "^")
		else
			ctx.mixed(ctx, c, name)
		end
		emit(c, "/str")
	elseif ctx.initializing then
		Source.fail(ctx.at, "Expected a constant initial value")
	elseif expr.kind == "op" then
		for _, arg in expr.args do
			expression(ctx, c, arg)
		end
		emit(c, if name == "^" then "L^" else name)
	elseif expr.kind == "call" then
		call(ctx, c, name, expr.args)
	end
	ctx.depth -= 1
end
Emitter.expression = expression

local function hasCall(expr: Expr): boolean
	if expr.kind == "call" then
		return true
	end
	for _, arg in expr.args do
		if hasCall(arg) then
			return true
		end
	end
	return false
end

function Emitter.logic(ctx: Context, c: Container, body: string)
	local text, temp = string.gsub(Source.trim(body), "^temp%s+", "")
	local ret = string.match(text, "^return%f[%W]%s*(.*)")
	local name, operator, value = string.match(text, "^([%w_\128-\255]+)%s*([+%-]?=)%s*(.*)")
	if not name then
		local var, op = string.match(text, "^([%w_\128-\255]+)%s*([+%-])%2$")
		if var and op then
			name, operator, value = var, op .. "=", "1"
		end
	end
	local expr: Expr? = nil
	emit(c, "ev")
	if ret then
		if not ctx.flow.isFunction then
			Source.fail(ctx.at, "Return statements can only be used in functions")
		end
		if ret == "" then
			emit(c, "void")
		else
			expr = Expression.parse(ret, ctx.at)
			expression(ctx, c, expr)
		end
		emit(c, "/ev")
		emit(c, "~ret")
	elseif name and operator and value then
		if temp > 0 then
			if
				ctx.flow.temps[name]
				or ctx.program.globals[name]
				or ctx.program.constants[name]
				or ctx.program.root.children[name]
			then
				Source.fail(ctx.at, `Duplicate variable '{name}'`)
			end
			ctx.flow.temps[name] = true
		elseif not variable(ctx.program, ctx.flow, name) then
			Source.fail(ctx.at, `Unresolved variable '{name}'`)
		end
		local key = if ctx.program.globals[name]
				or (temp == 0 and (not ctx.flow.parent or not ctx.flow.temps[name]))
			then "VAR="
			else "temp="
		if operator ~= "=" then
			emit(c, { ["VAR?"] = name })
		end
		expr = Expression.parse(value, ctx.at)
		expression(ctx, c, expr)
		if operator ~= "=" then
			emit(c, string.sub(operator, 1, 1))
			emit(c, { [key] = name, re = true })
			emit(c, "/ev")
		else
			emit(c, "/ev")
			emit(c, { [key] = name, re = if temp == 0 then true else nil })
		end
	else
		expr = Expression.parse(text, ctx.at)
		if temp > 0 or expr.kind ~= "call" then
			Source.fail(ctx.at, "Expected an assignment or function call")
		end
		expression(ctx, c, expr)
		emit(c, "pop")
		emit(c, "/ev")
	end
	if expr and hasCall(expr) then
		emit(c, "\n")
	end
end

function Emitter.diverts(ctx: Context, c: Container, text: string)
	if ctx.flow.isFunction then
		Source.fail(ctx.at, "Functions may not contain diverts")
	end
	local pos = 1
	while pos <= #text do
		local thread = string.sub(text, pos, pos + 1) == "<-"
		if not thread and string.sub(text, pos, pos + 1) ~= "->" then
			Source.fail(ctx.at, "Expected a divert")
		end
		pos = string.find(text, "%S", pos + 2) or #text + 1
		local pop = string.sub(text, pos, pos + 1) == "->"
		if pop then
			pos = string.find(text, "%S", pos + 2) or #text + 1
		end
		if pos > #text then
			if pop then
				ctx.terminations += 1
				emit(c, "ev")
				emit(c, "void")
				emit(c, "/ev")
				emit(c, "->->")
			elseif thread or string.match(text, "^%->%s*$") then
				Source.fail(ctx.at, "Expected a divert target")
			end
			break
		end
		local name = string.match(text, "^[%w_.\128-\255]+", pos)
		if not name then
			Source.fail(ctx.at, "Expected a divert target")
			return
		end
		pos = string.find(text, "%S", pos + #name) or #text + 1
		local args: { Expr } = {}
		if string.sub(text, pos, pos) == "(" then
			local last = Source.close(text, pos, ctx.at)
			args = Expression.parse("target" .. string.sub(text, pos, last), ctx.at).args
			pos = string.find(text, "%S", last + 1) or #text + 1
		end
		if not thread and pos > #text then
			ctx.terminations += 1
		end
		if name == "END" or name == "DONE" then
			emit(c, string.lower(name))
			continue
		end
		local indirect = variable(ctx.program, ctx.flow, name)
		if indirect then
			for _, param in ctx.flow.parameters do
				if param.name == name and not param.divert then
					Source.fail(ctx.at, `Mark the divert parameter as '-> {name}'`)
				end
			end
		end
		local _, flow = Parser.resolve(ctx.flow, name)
		if flow and flow.isFunction then
			Source.fail(ctx.at, `Cannot divert to function '{name}'`)
		end
		if pop or #args > 0 then
			emit(c, "ev")
		end
		arguments(ctx, c, name, args, flow, if flow and not indirect then #flow.parameters else nil)
		if pop then
			if indirect then
				emit(c, { ["VAR?"] = name })
			else
				link(ctx, emit(c, { ["^->"] = "" }), name)
			end
			emit(c, "/ev")
			emit(c, "->->")
		else
			if #args > 0 then
				emit(c, "/ev")
			end
			if thread then
				emit(c, "thread")
			end
			local key = if pos <= #text and not thread then "->t->" else "->"
			if indirect then
				emit(c, { [key] = name, var = true })
			else
				link(ctx, emit(c, { [key] = "" }), name)
			end
		end
	end
end

return Emitter
