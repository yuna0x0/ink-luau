--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
Copyright (c) 2025 inkle Ltd.
See LICENSE in the root of the source tree.
]]

-- ink-luau: a community-made port of ink, inkle's narrative scripting language.

local Compatibility = require("@self/Compatibility")
local Compiler = require("@self/compiler/Compiler")
local HostValues = require("@self/HostValues")
local InkList = require("@self/InkList")
local Source = require("@self/compiler/Source")
local Story = require("@self/Story")
local StoryState = require("@self/StoryState")

export type Compiler = Compiler.Compiler
export type Severity = Source.Severity
export type CompilerOptions = Compiler.Options
export type Story = Story.Story
export type StoryState = StoryState.StoryState
export type Choice = Story.Choice
export type ErrorType = Story.ErrorType
export type ErrorHandler = Story.ErrorHandler
export type VariableObserver = Story.VariableObserver
export type ExternalFunction = Story.ExternalFunction
export type InkList = InkList.InkList
export type InkListItem = InkList.InkListItem
export type TypedNumber = HostValues.TypedNumber

return table.freeze({
	-- Check the format versions of compiled stories and player saves.
	Compatibility = Compatibility,
	Compiler = table.freeze({ new = Compiler.new }),
	Story = table.freeze({ new = Story.new }),
	InkList = table.freeze({ new = InkList.new, FromString = InkList.FromString, is = InkList.is }),

	-- Make a number an ink float or integer, whatever its value is. By default
	-- whole numbers are integers.
	float = HostValues.float,
	int = HostValues.int,
})
