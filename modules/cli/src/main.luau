--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local process = require("@lune/process")
local args = table.clone(process.args)
local command = table.remove(args, 1)
local usage =
	"Usage: ink-luau compile [-c] [-o story.json] story.ink\n       ink-luau strings story.json strings.csv"
if command == "compile" then
	local compile = require("./compile")
	compile(args)
elseif command == "strings" then
	local strings = require("./strings")
	strings(args)
elseif not command or command == "--help" or command == "-h" then
	print(usage)
else
	require("@lune/stdio").ewrite(usage .. "\n")
	process.exit(1)
end
