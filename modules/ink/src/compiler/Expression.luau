--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

local Source = require("./Source")

export type Expr = {
	kind: string,
	name: string,
	args: { Expr },
}

local Expression = {}
local priorities: { [string]: number } = {
	["&&"] = 1,
	["||"] = 1,
	["=="] = 2,
	["!="] = 2,
	[">="] = 2,
	["<="] = 2,
	["<"] = 2,
	[">"] = 2,
	["?"] = 3,
	["!?"] = 3,
	["^"] = 3,
	["+"] = 4,
	["-"] = 5,
	["*"] = 6,
	["/"] = 7,
	["%"] = 8,
}
local aliases: { [string]: string } =
	{ ["and"] = "&&", ["or"] = "||", has = "?", hasnt = "!?", mod = "%" }
local word = "[%w_\128-\255]+"

local function node(kind: string, name: string, args: { Expr }?): Expr
	return { kind = kind, name = name, args = args or {} }
end

function Expression.parse(text: string, at: Source.Location): Expr
	local pos = 1
	local function skip()
		pos = string.find(text, "%S", pos) or #text + 1
	end
	local function take(token: string): boolean
		if string.sub(text, pos, pos + #token - 1) ~= token then
			return false
		end
		pos += #token
		skip()
		return true
	end
	local function path(): string
		local parts = {}
		repeat
			local part = string.match(text, "^" .. word, pos)
			if not part or string.match(part, "^%d+$") then
				return Source.fail(at, "Expected an identifier")
			end
			table.insert(parts, part)
			pos += #part
			skip()
		until not take(".")
		return table.concat(parts, ".")
	end
	local parse: (number, number) -> Expr
	local function arguments(depth: number): { Expr }
		local args = {}
		if take(")") then
			return args
		end
		repeat
			table.insert(args, parse(0, depth + 1))
		until not take(",")
		if not take(")") then
			return Source.fail(at, "Expected ')'")
		end
		return args
	end
	local function atom(depth: number): Expr
		if depth > 128 then
			return Source.fail(at, "Expression is too deeply nested")
		end
		if take("(") then
			local items = arguments(depth)
			if #items == 1 and items[1].kind ~= "variable" then
				return items[1]
			end
			for _, item in items do
				if item.kind ~= "variable" then
					return Source.fail(at, "Expected list item")
				end
			end
			return node("list", "", items)
		elseif string.sub(text, pos, pos) == '"' then
			local last = Source.close(text, pos, at)
			local content = string.sub(text, pos + 1, last - 1)
			pos = last + 1
			skip()
			return node("string", content)
		elseif take("->") then
			return node("target", path())
		end
		local token = string.match(text, "^" .. word, pos)
		local minus = take("-")
		if minus or take("!") or (token == "not" and take("not")) then
			local operand = atom(depth + 1)
			if operand.kind == "number" then
				if not minus then
					return node("bool", tostring(tonumber(operand.name) == 0))
				end
				local name = operand.name
				return node(
					"number",
					if string.sub(name, 1, 1) == "-" then string.sub(name, 2) else "-" .. name
				)
			elseif operand.kind == "bool" and not minus then
				return node("bool", tostring(operand.name == "false"))
			end
			return node("op", if minus then "_" else "!", { operand })
		end
		if not token then
			return Source.fail(at, `Expected expression near '{string.sub(text, pos, pos + 30)}'`)
		end
		if string.match(token, "^%d+$") then
			local literal = string.match(text, "^%d+%.%d*", pos) or token
			pos += #literal
			skip()
			return node("number", literal)
		end
		local name = path()
		if name == "true" or name == "false" then
			return node("bool", name)
		end
		if take("(") then
			return node("call", name, arguments(depth))
		end
		return node("variable", name)
	end
	function parse(minimum: number, depth: number): Expr
		local left = atom(depth)
		while pos <= #text do
			local op = string.sub(text, pos, pos + 1)
			if not priorities[op] then
				op = string.match(text, "^" .. word, pos) or string.sub(text, pos, pos)
			end
			local actual = aliases[op] or op
			local precedence = priorities[actual]
			if not precedence or precedence <= minimum then
				break
			end
			pos += #op
			skip()
			left = node("op", actual, { left, parse(precedence, depth + 1) })
		end
		return left
	end
	skip()
	local result = parse(0, 0)
	if pos <= #text then
		return Source.fail(at, `Unexpected expression text '{string.sub(text, pos, pos + 30)}'`)
	end
	return result
end

return Expression
