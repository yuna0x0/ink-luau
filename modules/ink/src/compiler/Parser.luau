--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

local Expression = require("./Expression")
local Source = require("./Source")
local InkList = require("../InkList")
local ListDefinition = require("../ListDefinition")
local Objects = require("../Objects")
local OrderedMap = require("../OrderedMap")

type Line = Source.Line
type Parameter = { name: string, ref: boolean, divert: boolean }
export type Flow = {
	at: Source.Location,
	parent: Flow?,
	children: { [string]: Flow },
	order: { Flow },
	labels: { [string]: Objects.Container },
	temps: { [string]: boolean },
	parameters: { Parameter },
	isFunction: boolean,
	endsInNote: boolean,
	container: Objects.Container,
	body: { Line },
}
type Declaration = { at: Line, name: string, value: Expression.Expr?, list: InkList.InkList? }
export type Program = {
	root: Flow,
	options: Source.Options,
	constants: { [string]: Expression.Expr },
	globals: { [string]: boolean },
	declarations: { Declaration },
	externals: { [string]: number },
	lists: { ListDefinition.ListDefinition },
	items: { [string]: ListDefinition.InkListItem },
	ambiguous: { [string]: boolean },
}

local Parser = {}

local identifier = "[%w_\128-\255]+"
local function checkName(name: string, at: Source.Location)
	if
		not string.match(name, "^" .. identifier .. "$")
		or string.match(name, "^%d+$")
		or name == "true"
		or name == "false"
	then
		Source.fail(at, `Invalid name '{name}'`)
	end
end

local function signature(text: string, line: Line): (string, { Parameter })
	local name, args = string.match(text, "^(" .. identifier .. ")%s*%((.-)%)%s*$")
	if not name then
		name = Source.trim(text)
	end
	checkName(name, line)
	local params: { Parameter } = {}
	if args and Source.trim(args) ~= "" then
		for _, item in string.split(args, ",") do
			local arg, ref = string.gsub(Source.trim(item), "^ref%s+", "")
			local param, divert = string.gsub(arg, "^%->%s*", "")
			checkName(param, line)
			table.insert(params, { name = param, ref = ref > 0, divert = divert > 0 })
		end
	end
	return name, params
end

local function newFlow(at: Source.Location, parent: Flow?, count: boolean): Flow
	local container = Objects.newContainer()
	container.visitsShouldBeCounted = count
	return {
		at = at,
		parent = parent,
		container = container,
		isFunction = false,
		endsInNote = false,
		parameters = {},
		labels = {},
		temps = {},
		children = {},
		order = {},
		body = {},
	}
end

local function declareList(program: Program, decl: Declaration, text: string)
	local values: OrderedMap.OrderedMap<string, number> = OrderedMap.new() :: any
	local active: { string } = {}
	local number = 0
	for _, entry in string.split(text, ",") do
		local item = Source.trim(entry)
		local selected = string.match(item, "^%((.-)%)")
		if selected then
			item = Source.trim((string.gsub(item, "^%((.-)%)", "%1")))
		end
		local name, explicit = string.match(item, "^(" .. identifier .. ")%s*=%s*(%-?%d+)$")
		name = name or item
		checkName(name, decl.at)
		if values.values[name] then
			Source.fail(decl.at, `Duplicate list item '{name}'`)
		end
		number = tonumber(explicit) or number + 1
		OrderedMap.set(values, name, number)
		if selected then
			table.insert(active, name)
		end
	end
	local def = ListDefinition.new(decl.name, values)
	table.insert(program.lists, def)
	for name, item in def.items.values do
		program.ambiguous[name] = program.items[name] ~= nil
		program.items[name] = item
		program.items[item.fullName] = item
	end
	local list = InkList.new()
	list:SetInitialOriginNames({ decl.name })
	for _, name in active do
		InkList.insert(list, def.items.values[name])
	end
	decl.list = list
end

function Parser.parse(text: string, options: Source.Options): Program
	local count = options.countAllVisits == true
	local root = newFlow({ file = options.sourceFilename, line = 1 }, nil, count)
	local program: Program = {
		root = root,
		options = options,
		globals = {},
		declarations = {},
		externals = {},
		constants = {},
		lists = {},
		items = {},
		ambiguous = {},
	}
	local knot, current = root, root
	local lines = Source.read(text, options)
	local index = 1
	while index <= #lines do
		local line = lines[index]
		index += 1
		if string.match(line.text, "^LIST%s+") then
			local parts = { line.text }
			while
				index <= #lines
				and (
					string.match(parts[#parts], "[=,]%s*$") or string.match(lines[index].text, "^,")
				)
			do
				table.insert(parts, lines[index].text)
				index += 1
			end
			line.text = table.concat(parts, " ")
		end
		local equals, header = string.match(line.text, "^(=+)%s*(.-)%s*=*%s*$")
		local keyword, rest = string.match(line.text, "^(%u+)%s+(.+)")
		if equals then
			local parent = if #equals >= 2 then root else knot
			local body, func = string.gsub(header :: string, "^function%s+", "")
			local name, parameters = signature(body, line)
			if #equals == 1 and (func > 0 or parent.isFunction) then
				Source.fail(line, "Functions cannot be stitches or contain stitches")
			end
			if parent.children[name] then
				Source.fail(line, `Duplicate flow '{name}'`)
			end
			current = newFlow(line, parent, count)
			current.container.name = name
			current.isFunction = func > 0
			current.parameters = parameters
			for _, param in parameters do
				if current.temps[param.name] then
					Source.fail(line, `Duplicate argument '{param.name}'`)
				end
				current.temps[param.name] = true
			end
			parent.children[name] = current
			table.insert(parent.order, current)
			if #equals >= 2 then
				knot = current
			end
		elseif keyword == "VAR" or keyword == "CONST" or keyword == "LIST" then
			local name, value = string.match(rest :: string, "^(" .. identifier .. ")%s*=%s*(.+)")
			if not name then
				return Source.fail(line, `Expected {keyword} name and initial value`)
			end
			checkName(name, line)
			if program.globals[name] or (keyword ~= "CONST" and program.constants[name]) then
				Source.fail(line, `Duplicate declaration '{name}'`)
			end
			if keyword == "CONST" then
				local expr = Expression.parse(value, line)
				if
					expr.kind ~= "bool"
					and expr.kind ~= "number"
					and expr.kind ~= "string"
					and expr.kind ~= "target"
				then
					Source.fail(line, "Expected a constant initial value")
				end
				local previous = program.constants[name]
				if previous and (previous.name ~= expr.name or previous.kind ~= expr.kind) then
					Source.fail(line, `Conflicting constant '{name}'`)
				end
				program.constants[name] = expr
			else
				local decl: Declaration = { at = line, name = name }
				program.globals[name] = true
				table.insert(program.declarations, decl)
				if keyword == "LIST" then
					declareList(program, decl, value)
				else
					decl.value = Expression.parse(value, line)
				end
			end
		elseif keyword == "EXTERNAL" then
			local name, params = signature(rest :: string, line)
			if program.externals[name] then
				Source.fail(line, `Duplicate EXTERNAL '{name}'`)
			end
			program.externals[name] = #params
		elseif Source.trim(line.text) == "}" then
			Source.report(options, line, "Unexpected closing brace", "Warning")
		elseif string.match(line.text, "^TODO%s*:") then
			current.endsInNote = true
			Source.report(options, line, (string.gsub(line.text, "^TODO%s*:%s*", "")), "Author")
		else
			current.endsInNote = false
			table.insert(current.body, line)
		end
	end
	local function validate(scope: Flow)
		for name, child in scope.children do
			if program.globals[name] or program.constants[name] then
				Source.fail(child.at, `Flow '{name}' conflicts with a declaration`)
			end
			for _, param in child.parameters do
				if
					program.globals[param.name]
					or program.constants[param.name]
					or root.children[param.name]
				then
					Source.fail(child.at, `Argument '{param.name}' conflicts with a declaration`)
				end
			end
			validate(child)
		end
	end
	validate(root)
	return program
end

-- Match a short name in its enclosing knot before looking at other flows.
function Parser.resolve(flow: Flow, name: string): (Objects.Container?, Flow?)
	local parts = string.split(name, ".")
	local scope: Flow? = flow
	while scope do
		local here: Flow = scope
		for i, part in parts do
			if i == #parts then
				if here.labels[part] then
					return here.labels[part], nil
				end
				if here.children[part] then
					return here.children[part].container, here.children[part]
				end
				for _, child in here.order do
					if child.labels[part] then
						return child.labels[part], nil
					end
					if child.children[part] then
						return child.children[part].container, child.children[part]
					end
				end
			end
			if not here.children[part] then
				break
			end
			here = here.children[part]
		end
		scope = scope.parent
	end
	return nil, nil
end

return Parser
