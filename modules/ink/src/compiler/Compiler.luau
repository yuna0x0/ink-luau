--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

local Emitter = require("./Emitter")
local Parser = require("./Parser")
local Source = require("./Source")
local Weave = require("./Weave")
local ListDefinitions = require("../ListDefinitions")
local Objects = require("../Objects")
local Story = require("../Story")

export type Options = Source.Options
export type Compiler = {
	_source: string,
	_options: Options,
	read Compile: (self: Compiler) -> Story.Story?,
}
local Compiler = {}
local methods = {}
local metatable = { __index = methods }

local function generate(ctx: Emitter.Context, flow: Parser.Flow)
	ctx.flow = flow
	ctx.at = flow.at
	local c = flow.container
	if flow.parent then
		c.source = { file = flow.at.file, line = flow.at.line }
	end
	for i = #flow.parameters, 1, -1 do
		Emitter.emit(c, { ["temp="] = flow.parameters[i].name })
	end
	if not flow.parent then
		table.insert(flow.body, { text = "-", file = flow.at.file, line = 0 })
		table.insert(flow.body, { text = "-> DONE", file = flow.at.file, line = 0 })
	end
	if #flow.body > 0 then
		local weave = Emitter.container()
		Objects.addContent(c, weave)
		Weave.generate(ctx, weave, flow.body)
	elseif flow.order[1] and #flow.order[1].parameters == 0 then
		Emitter.jump(ctx, c, flow.order[1].container)
	end
	if not flow.parent then
		Emitter.emit(c, "done")
	end
	for _, child in flow.order do
		Objects.addNamedContent(c, child.container)
		generate(ctx, child)
	end
end

local function compile(text: string, options: Options): Story.Story
	local program = Parser.parse(text, options)
	local root = program.root
	local ctx: Emitter.Context = {
		program = program,
		flow = root,
		at = root.at,
		links = {},
		mixed = Weave.mixed,
		depth = 0,
		initializing = false,
		terminations = 0,
		tag = false,
	}
	generate(ctx, root)
	if #program.declarations > 0 or next(root.temps) ~= nil then
		local globals = Emitter.container("global decl")
		Objects.addNamedContent(root.container, globals)
		ctx.flow = root
		ctx.initializing = true
		Emitter.emit(globals, "ev")
		for _, decl in program.declarations do
			ctx.at = decl.at
			if decl.list then
				Objects.addContent(globals, Objects.newList(decl.list))
			elseif decl.value then
				Emitter.expression(ctx, globals, decl.value)
			end
			Emitter.emit(globals, { ["VAR="] = decl.name })
		end
		Emitter.emit(globals, "/ev")
		Emitter.emit(globals, "end")
	end
	Emitter.resolve(ctx)
	return Story.fromContainer(root.container, ListDefinitions.new(program.lists))
end

-- A compiler for one ink source. It does nothing until `Compile` is called.
function Compiler.new(source: string, options: Options?): Compiler
	return setmetatable({ _source = source, _options = options or ({} :: Options) }, metatable)
end

-- Compiles the source and returns the story, ready to play. An error in the source
-- is raised. With an `errorHandler` it is reported there and the result is nil.
function methods.Compile(self: Compiler): Story.Story?
	local handler = self._options.errorHandler
	if not handler then
		return compile(self._source, self._options)
	end
	local ok, result = pcall(compile, self._source, self._options)
	if ok then
		return result
	end
	handler(tostring(result), "Error")
	return nil
end

return Compiler
