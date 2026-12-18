--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- The address of a piece of content: a list of components, each of which is a
-- name, an index into a container (counted from 0, as in compiled stories), or
-- "^" for the parent.

local Numbers = require("./Numbers")

export type Component = string | number

export type Path = typeof(setmetatable(
	{} :: {
		components: { Component },
		isRelative: boolean,
		componentsString: string,
	},
	{} :: { __tostring: (any) -> string }
))

local PARENT = "^"

local metatable = {
	__tostring = function(path: any): string
		return path.componentsString
	end,
}

local Path = {}

Path.PARENT = PARENT

function Path.new(components: { Component }, isRelative: boolean?): Path
	local names = table.create(#components) :: { string }
	for i, component in components do
		names[i] = if type(component) == "number" then Numbers.formatInt(component) else component
	end
	local text = table.concat(names, ".")
	return setmetatable({
		components = components,
		isRelative = isRelative == true,
		componentsString = if isRelative then "." .. text else text,
	}, metatable)
end

function Path.parse(text: string): Path
	local isRelative = string.sub(text, 1, 1) == "."
	if isRelative then
		text = string.sub(text, 2)
	end

	local components: { Component } = {}
	if text ~= "" then
		for _, part in string.split(text, ".") do
			local index = if string.find(part, "^%d+$") then tonumber(part) else nil
			table.insert(components, if index and index <= Numbers.MAX_INT then index else part)
		end
	end
	-- As in the reference implementation, the text of a relative path that was
	-- read from a string does not include the leading dot.
	return setmetatable({
		components = components,
		isRelative = isRelative,
		componentsString = text,
	}, metatable)
end

function Path.isPath(value: any): boolean
	return type(value) == "table" and getmetatable(value) == metatable
end

function Path.last(path: Path): Component?
	return path.components[#path.components]
end

-- The path without its first component.
function Path.tail(path: Path): Path
	local count = #path.components
	if count >= 2 then
		return Path.new(table.move(path.components, 2, count, 1, {}))
	end
	return Path.new({}, true)
end

function Path.append(path: Path, other: Path): Path
	local upwardMoves = 0
	while other.components[upwardMoves + 1] == PARENT do
		upwardMoves += 1
	end
	local kept = math.max(#path.components - upwardMoves, 0)
	local components = table.move(path.components, 1, kept, 1, {})
	table.move(other.components, upwardMoves + 1, #other.components, #components + 1, components)
	return Path.new(components)
end

function Path.appendComponent(path: Path, component: Component): Path
	local components = table.clone(path.components)
	table.insert(components, component)
	return Path.new(components)
end

function Path.equals(left: Path, right: Path): boolean
	if #left.components ~= #right.components or left.isRelative ~= right.isRelative then
		return false
	end
	for i, component in left.components do
		if component ~= right.components[i] then
			return false
		end
	end
	return true
end

return Path
