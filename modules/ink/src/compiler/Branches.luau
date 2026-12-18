--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

local Emitter = require("./Emitter")
local Expression = require("./Expression")
local Source = require("./Source")
local Objects = require("../Objects")
local Serialisation = require("../Serialisation")

type Context = Emitter.Context
type Container = Objects.Container
type Weave = (Context, Container, { Source.Line }) -> ()
type Branch = { at: Source.Location?, test: string?, lines: { Source.Line }, inline: string? }
local emit, jump, container = Emitter.emit, Emitter.jump, Emitter.container
local Branches = {}

-- Only top-level separators split branches. A double bar in sequence content leaves an empty branch.
local function separator(text: string, token: string, at: Source.Location, start: number?): number?
	local pos = start or 1
	while pos <= #text do
		local ch = string.sub(text, pos, pos)
		if ch == "\\" then
			pos += 1
		elseif ch == "{" then
			pos = Source.close(text, pos, at)
		elseif ch == '"' then
			local endQuote = string.find(text, '"', pos + 1, true)
			if endQuote then
				pos = Source.close(text, pos, at)
			end
		elseif ch == token then
			return pos
		end
		pos += 1
	end
	return nil
end

local function inlineBranches(text: string, at: Source.Location): { Branch }
	local branches: { Branch } = {}
	local pos = 1
	while true do
		local stop = separator(text, "|", at, pos)
		table.insert(
			branches,
			{ lines = {}, inline = string.sub(text, pos, if stop then stop - 1 else #text) }
		)
		if not stop then
			break
		end
		pos = stop + 1
	end
	return branches
end

local function blocks(ctx: Context, text: string, sequence: boolean): { Branch }
	local branches: { Branch } = {}
	local current: Branch? = nil
	for _, line in Source.lines(text, ctx.at) do
		local content = line.text
		if string.sub(content, 1, 1) == "-" and string.sub(content, 2, 2) ~= ">" then
			content = Source.trim(string.sub(content, 2))
			local colon = if sequence then nil else separator(content, ":", line)
			current = { lines = {}, at = { file = line.file, line = line.line } } :: Branch
			if colon then
				current.test = Source.trim(string.sub(content, 1, colon - 1))
				content = Source.trim(string.sub(content, colon + 1))
			end
			table.insert(branches, current)
		elseif not current then
			current = { lines = {} } :: Branch
			table.insert(branches, current)
		end
		if current and content ~= "" then
			table.insert(current.lines, { text = content, file = line.file, line = line.line })
		end
	end
	return branches
end

local function contents(ctx: Context, b: Container, branch: Branch, weave: Weave, sequence: boolean)
	if branch.inline then
		ctx.mixed(ctx, b, branch.inline, true)
	elseif not sequence or #branch.lines > 0 then
		emit(b, "\n")
		weave(ctx, b, branch.lines)
	end
end

local function condition(
	ctx: Context,
	parent: Container,
	query: string?,
	branches: { Branch },
	weave: Weave
)
	if query then
		emit(parent, "ev")
		Emitter.expression(ctx, parent, Expression.parse(query, ctx.at))
		emit(parent, "/ev")
		if #branches == 0 or branches[1].test == "else" then
			table.insert(branches, 1, { lines = {} })
		end
	end
	local switch = query ~= nil and branches[1].test ~= nil
	local fallback = false
	local finish = Serialisation.readObject("nop")
	for i, branch in branches do
		local test = branch.test
		if fallback then
			Source.fail(ctx.at, "Unexpected branch after else")
		end
		fallback = test == "else" or (test == nil and i > 1)
		local branchContainer = container()
		branchContainer.source = branch.at
		Objects.addContent(parent, branchContainer)
		if test and not fallback then
			if switch then
				emit(branchContainer, "du")
			end
			emit(branchContainer, "ev")
			Emitter.expression(ctx, branchContainer, Expression.parse(test, ctx.at))
			if switch then
				emit(branchContainer, "==")
			end
			emit(branchContainer, "/ev")
		end
		local b = container("b")
		Objects.addNamedContent(branchContainer, b)
		jump(ctx, branchContainer, b, if fallback then nil else true)
		if switch then
			emit(b, "pop")
		end
		contents(ctx, b, branch, weave, false)
		jump(ctx, b, finish)
	end
	if switch and not fallback then
		emit(parent, "pop")
	end
	Objects.addContent(parent, finish)
end

local function sequence(
	ctx: Context,
	parent: Container,
	mode: string,
	branches: { Branch },
	weave: Weave
)
	local once = string.find(mode, "!", 1, true) ~= nil
	local cycle = string.find(mode, "&", 1, true) ~= nil
	local shuffle = string.find(mode, "~", 1, true) ~= nil
	local stopping = mode == "" or string.find(mode, "$", 1, true) ~= nil
	if #branches == 0 or (cycle and (shuffle or stopping or once)) or (stopping and once) then
		Source.fail(ctx.at, "Invalid sequence")
	end
	if once then
		table.insert(branches, { lines = {} })
	end
	local count = #branches
	local c = container()
	c.visitsShouldBeCounted = true
	c.countingAtStartOnly = true
	Objects.addContent(parent, c)
	emit(c, "ev")
	emit(c, "visit")
	if once or stopping then
		emit(c, count - 1)
		emit(c, "MIN")
	elseif cycle then
		emit(c, count)
		emit(c, "%")
	end
	if shuffle then
		local skip = Serialisation.readObject("nop")
		if once or stopping then
			emit(c, "du")
			emit(c, count - 1)
			emit(c, "==")
			jump(ctx, c, skip, true)
		end
		emit(c, if stopping or once then count - 1 else count)
		emit(c, "seq")
		if once or stopping then
			Objects.addContent(c, skip)
		end
	end
	emit(c, "/ev")
	local finish = Serialisation.readObject("nop")
	for i, branch in branches do
		local b = container(`s{i - 1}`)
		if #branch.lines == 0 then
			b.source = branch.at
		end
		Objects.addNamedContent(c, b)
		emit(c, "ev")
		emit(c, "du")
		emit(c, i - 1)
		emit(c, "==")
		emit(c, "/ev")
		jump(ctx, c, b, true)
		emit(b, "pop")
		contents(ctx, b, branch, weave, true)
		jump(ctx, b, finish)
	end
	Objects.addContent(c, finish)
end

local modes: { [string]: string } = { once = "!", cycle = "&", stopping = "$", shuffle = "~" }
function Branches.inline(ctx: Context, parent: Container, text: string, weave: Weave)
	if ctx.initializing then
		Source.fail(ctx.at, "Initial strings must be plain text")
	end
	text = string.gsub(text, "^[ \t]+", "")
	local multiline = string.find(text, "\n", 1, true) ~= nil
	local colon = separator(text, ":", ctx.at)
	if colon and string.find(string.sub(text, 1, colon - 1), "\n", 1, true) then
		colon = nil
	end
	local query = if colon then Source.trim(string.sub(text, 1, colon - 1)) else nil
	local mode = ""
	if string.match(text, "^[!&~$]") then
		mode = string.match(text, "^([!&~$]+)") or ""
		text = string.sub(text, #mode + 1)
		query = nil
	elseif query then
		for word in string.gmatch(query, "%S+") do
			if not modes[word] then
				mode = ""
				break
			end
			mode ..= modes[word]
		end
		text = string.sub(text, (colon :: number) + 1)
	end
	local branches = if multiline
		then blocks(ctx, text, mode ~= "")
		else inlineBranches(text, ctx.at)
	if mode ~= "" or (not query and not multiline and #branches > 1) then
		sequence(ctx, parent, mode, branches, weave)
	elseif query or multiline then
		if not query and #branches > 0 and not branches[1].test then
			sequence(ctx, parent, "", branches, weave)
		else
			condition(ctx, parent, query, branches, weave)
		end
	else
		emit(parent, "ev")
		Emitter.expression(ctx, parent, Expression.parse(text, ctx.at))
		emit(parent, "out")
		emit(parent, "/ev")
	end
end

return Branches
