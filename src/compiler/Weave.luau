--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

local Branches = require("./Branches")
local Emitter = require("./Emitter")
local Expression = require("./Expression")
local Source = require("./Source")
local Objects = require("../Objects")

type Context = Emitter.Context
type Container = Objects.Container
type Line = Source.Line
type Point = { kind: string, depth: number, text: string, at: Line }
type LooseEnd = {
	container: Container,
	depth: number,
	gather: boolean,
	at: Line,
	terminated: boolean,
}

local emit, link, jump, container = Emitter.emit, Emitter.link, Emitter.jump, Emitter.container
local add, named = Objects.addContent, Objects.addNamedContent
local Weave = {}
local generate: (Context, Container, { Line }) -> ()

local function mark(c: Container, first: number, at: Source.Location)
	local location = { file = at.file, line = at.line }
	for i = first, #c.content do
		local obj = c.content[i]
		if not obj.source then
			obj.source = location
		end
	end
end

local function mixed(ctx: Context, c: Container, text: string, inline: boolean?)
	local pos, start = 1, 1
	local lineNumber = ctx.at.line
	local active = ctx.tag
	local pieces: { string } = {}
	local function flush()
		if pos > start then
			table.insert(pieces, string.sub(text, start, pos - 1))
		end
		if #pieces > 0 then
			add(c, Objects.newString(table.concat(pieces)))
			table.clear(pieces)
		end
	end
	while pos <= #text do
		local ch = string.sub(text, pos, pos)
		local pair = string.sub(text, pos, pos + 1)
		if ch == "\\" then
			table.insert(
				pieces,
				string.sub(text, start, pos - 1) .. string.sub(text, pos + 1, pos + 1)
			)
			pos += 2
		elseif ch == "#" then
			flush()
			if ctx.tag then
				emit(c, "/#")
				ctx.tag = false
			end
			emit(c, "#")
			ctx.tag = true
			pos = string.find(text, "%S", pos + 1) or #text + 1
		elseif pair == "<>" then
			flush()
			emit(c, "<>")
			pos += 2
		elseif ch == "{" then
			flush()
			local last = Source.close(text, pos, ctx.at)
			local before = ctx.tag
			local at = ctx.at
			ctx.at = { file = at.file, line = lineNumber }
			local body = string.sub(text, pos + 1, last - 1)
			local first = #c.content + 1
			Branches.inline(ctx, c, body, generate)
			mark(c, first, ctx.at)
			ctx.at = at
			local _, newlines = string.gsub(body, "\n", "")
			lineNumber += newlines
			if not before and ctx.tag then
				emit(c, "/#")
				ctx.tag = false
			end
			pos = last + 1
		elseif pair == "->" or pair == "<-" then
			flush()
			if ctx.initializing then
				Source.fail(ctx.at, "Initial strings cannot contain diverts")
			end
			if ctx.tag then
				emit(c, "/#")
				ctx.tag = false
			end
			Emitter.diverts(ctx, c, string.sub(text, pos))
			return
		elseif ch == "}" then
			Source.fail(ctx.at, "Unexpected '}'")
		else
			pos += 1
			continue
		end
		start = pos
	end
	flush()
	if not inline and not active and ctx.tag then
		emit(c, "/#")
		ctx.tag = false
	end
end
Weave.mixed = mixed

local function splitDivert(text: string, at: Source.Location): (string, string?)
	local pos = 1
	while pos <= #text do
		local ch = string.sub(text, pos, pos)
		if ch == "\\" then
			pos += 1
		elseif ch == "{" or ch == "[" then
			pos = Source.close(text, pos, at)
		elseif string.sub(text, pos, pos + 1) == "->" or string.sub(text, pos, pos + 1) == "<-" then
			return string.sub(text, 1, pos - 1), string.sub(text, pos)
		end
		pos += 1
	end
	return text, nil
end

local function emitLine(ctx: Context, c: Container, text: string)
	if text == "\n" then
		emit(c, "\n")
		return
	end
	if string.match(text, "^TODO%s*:") then
		Source.report(
			ctx.program.options,
			ctx.at,
			(string.gsub(text, "^TODO%s*:%s*", "")),
			"Author"
		)
		return
	end
	if string.sub(text, 1, 1) == "~" then
		Emitter.logic(ctx, c, string.sub(text, 2))
		return
	end
	local body, divert = splitDivert(text, ctx.at)
	body = Source.trim(body)
	local start = #c.content
	mixed(ctx, c, body)
	if divert then
		local last = c.content[#c.content]
		if #c.content > start and last.kind == "String" then
			last.value ..= " "
		end
		Emitter.diverts(ctx, c, divert)
	end
	if body ~= "" and string.sub(body, 1, 1) ~= "#" then
		emit(c, "\n")
	end
end

local function line(ctx: Context, c: Container, text: string)
	local first = #c.content + 1
	emitLine(ctx, c, text)
	mark(c, first, ctx.at)
end

local function label(ctx: Context, c: Container, text: string): string
	local name, rest = string.match(text, "^%(%s*([%w_\128-\255]+)%s*%)%s*(.*)$")
	if not name then
		return text
	end
	if ctx.flow.labels[name] or ctx.flow.children[name] or ctx.program.root.children[name] then
		Source.fail(ctx.at, `Duplicate label '{name}'`)
	end
	ctx.flow.labels[name] = c
	return rest :: string
end

local function choice(ctx: Context, parent: Container, point: Point, index: number): Container
	if ctx.flow.isFunction then
		Source.fail(ctx.at, "Functions cannot contain choices")
	end
	local outer = container()
	local inner = container(`c-{index}`)
	outer.source = { file = ctx.at.file, line = ctx.at.line }
	add(parent, outer)
	named(parent, inner)
	local once = point.kind == "*"
	inner.visitsShouldBeCounted = once or ctx.program.options.countAllVisits == true
	inner.countingAtStartOnly = true
	local text = label(ctx, inner, point.text)
	local tests: { Expression.Expr } = {}
	while string.sub(text, 1, 1) == "{" do
		local close = Source.close(text, 1, ctx.at)
		local test = string.sub(text, 2, close - 1)
		if string.find(test, "[:|]") and not string.find(test, "||", 1, true) then
			break
		end
		table.insert(tests, Expression.parse(test, ctx.at))
		text = string.gsub(string.sub(text, close + 1), "^%s+", "")
	end
	local start, divert = splitDivert(text, ctx.at)
	local option, ending = "", ""
	local pos = 1
	while pos <= #start do
		local ch = string.sub(start, pos, pos)
		if ch == "\\" then
			pos += 1
		elseif ch == "{" then
			pos = Source.close(start, pos, ctx.at)
		elseif ch == "[" then
			local last = Source.close(start, pos, ctx.at)
			option = string.sub(start, pos + 1, last - 1)
			ending = string.sub(start, last + 1)
			start = string.sub(start, 1, pos - 1)
			break
		end
		pos += 1
	end
	local flags = if once then 16 else 0
	if start == "" and option == "" and ending == "" then
		flags += 8
		if not divert then
			Source.report(ctx.program.options, ctx.at, "Empty default choice", "Warning")
		end
	elseif start == "" and option == "" then
		Source.report(ctx.program.options, ctx.at, "Blank choice", "Warning")
	end
	local evaluate = start ~= "" or option ~= "" or #tests > 0
	if evaluate then
		emit(outer, "ev")
	end
	if start ~= "" then
		flags += 2
		-- The start of a choice runs twice, once to display it and once
		-- on selection. Each invocation supplies its own return target.
		local shared = container("s")
		named(outer, shared)
		mixed(ctx, shared, start)
		emit(shared, { ["->"] = "$r", var = true })
		local first, second = container("$r1"), container("$r2")
		link(ctx, emit(outer, { ["^->"] = "" }), first)
		emit(outer, { ["temp="] = "$r" })
		emit(outer, "str")
		jump(ctx, outer, shared)
		add(outer, first)
		emit(outer, "/str")
		emit(inner, "ev")
		link(ctx, emit(inner, { ["^->"] = "" }), second)
		emit(inner, "/ev")
		emit(inner, { ["temp="] = "$r" })
		jump(ctx, inner, shared)
		add(inner, second)
	end
	if option ~= "" then
		flags += 4
		emit(outer, "str")
		mixed(ctx, outer, option)
		emit(outer, "/str")
	end
	if #tests > 0 then
		flags += 1
		for i, test in tests do
			Emitter.expression(ctx, outer, test)
			if i > 1 then
				emit(outer, "&&")
			end
		end
	end
	if evaluate then
		emit(outer, "/ev")
	end
	link(ctx, emit(outer, { ["*"] = "", flg = flags }), inner)
	mixed(ctx, inner, ending)
	if divert and Source.trim(divert) ~= "->" then
		Emitter.diverts(ctx, inner, divert)
	end
	emit(inner, "\n")
	mark(inner, 1, ctx.at)
	return inner
end

local function classify(at: Line): Point
	local text = at.text
	local kind = string.sub(text, 1, 1)
	local depth = 0
	local pos = 1
	if kind == "+" or kind == "*" or kind == "-" then
		while string.sub(text, pos, pos) == kind and string.sub(text, pos, pos + 1) ~= "->" do
			depth += 1
			pos = string.find(text, "%S", pos + 1) or #text + 1
		end
	end
	return { kind = kind, depth = depth, at = at, text = string.sub(text, pos) }
end

-- A gather joins the open paths of the preceding section. Nested weaves
-- transfer their open paths to the next gather at a shallower depth.
local function section(
	ctx: Context,
	root: Container,
	points: { Point },
	index: number,
	depth: number,
	outerDepth: number
): (number, { LooseEnd })
	if depth > 128 then
		Source.fail(ctx.at, "Weave is too deeply nested")
	end
	local current, output = root, root
	local choices, gathers = 0, 0
	local seenChoice = false
	local loose: { LooseEnd } = {}
	local previous: LooseEnd? = nil
	local function removePrevious()
		if previous then
			local i = table.find(loose, previous)
			if i then
				table.remove(loose, i)
			end
			previous = nil
		end
	end
	while index <= #points do
		local point = points[index]
		ctx.at = point.at
		local start = ctx.terminations
		if point.depth == 0 then
			line(ctx, output, point.text)
		elseif point.depth <= outerDepth then
			break
		elseif point.depth > depth then
			local nested = container()
			add(output, nested)
			local nextIndex, ends = section(ctx, nested, points, index, point.depth, depth)
			removePrevious()
			table.move(ends, 1, #ends, #loose + 1, loose)
			output = current
			index = nextIndex
			continue
		elseif point.kind == "-" then
			local gather = container()
			local rest = label(ctx, gather, point.text)
			if rest == point.text then
				gather.name = `g-{gathers}`
				gathers += 1
			else
				gather.name = string.match(point.text, "^%(%s*([%w_\128-\255]+)")
			end
			if ctx.at.line > 0 then
				gather.source = { file = ctx.at.file, line = ctx.at.line }
			end
			gather.countingAtStartOnly = true
			gather.visitsShouldBeCounted = ctx.program.options.countAllVisits == true
			if seenChoice then
				named(root, gather)
			else
				add(current, gather)
			end
			for _, tail in loose do
				if not tail.gather or tail.depth ~= depth then
					jump(ctx, tail.container, gather)
				end
			end
			table.clear(loose)
			current, output = gather, gather
			seenChoice = false
			previous = {
				container = gather,
				gather = true,
				depth = depth,
				at = point.at,
				terminated = false,
			}
			table.insert(loose, previous)
			if rest ~= "" then
				line(ctx, gather, rest)
			end
		else
			if previous and previous.gather then
				removePrevious()
			end
			output = choice(ctx, current, point, choices)
			choices += 1
			seenChoice = true
			previous = {
				container = output,
				gather = false,
				depth = depth,
				at = point.at,
				terminated = false,
			}
			table.insert(loose, previous)
		end
		if previous then
			previous.at = point.at
			previous.terminated = previous.terminated or ctx.terminations > start
		end
		index += 1
	end
	return index, loose
end

function generate(ctx: Context, root: Container, lines: { Line })
	local at = ctx.at
	local points: { Point } = {}
	local i = 1
	while i <= #lines do
		local source = lines[i]
		local point = classify(source)
		if point.depth > 0 and point.kind == "-" then
			local name, rest = string.match(point.text, "^(%(%s*[%w_\128-\255]+%s*%))%s*(.*)$")
			local content = rest or point.text
			point.text = name or ""
			table.insert(points, point)
			if content ~= "" then
				table.insert(
					points,
					classify({ text = content, file = source.file, line = source.line })
				)
			end
		else
			if point.depth > 0 then
				local body, labelCount =
					string.gsub(point.text, "^%(%s*[%w_\128-\255]+%s*%)%s*", "")
				local continuation = labelCount > 0
				while true do
					while string.sub(body, 1, 1) == "{" do
						body = string.gsub(
							string.sub(body, Source.close(body, 1, source) + 1),
							"^%s+",
							""
						)
						continuation = true
					end
					if body ~= "" or not continuation or not lines[i + 1] then
						break
					end
					local nextLine = lines[i + 1]
					if classify(nextLine).depth > 0 then
						break
					end
					i += 1
					body = nextLine.text
					point.text ..= body
					continuation = false
				end
			end
			table.insert(points, point)
		end
		i += 1
	end
	local start = ctx.terminations
	local _, ends = section(ctx, root, points, 1, 1, 0)
	local nested = lines ~= ctx.flow.body
	if nested then
		for _, tail in ends do
			if not tail.gather and not tail.terminated then
				Source.fail(tail.at, "Choices inside branches need to explicitly divert afterwards")
			end
		end
	elseif ctx.flow.parent and not ctx.flow.isFunction and not ctx.flow.endsInNote then
		local warning = "Apparent loose end. Add a choice, divert or '-> DONE'."
		if #ends == 0 and ctx.terminations == start and #lines > 0 then
			Source.report(ctx.program.options, lines[#lines], warning, "Warning")
		end
		for _, tail in ends do
			if not tail.terminated then
				Source.report(ctx.program.options, tail.at, warning, "Warning")
			end
		end
	end
	ctx.at = at
end
Weave.generate = generate

return Weave
