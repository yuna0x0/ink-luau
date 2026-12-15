--!strict

-- ink-luau: a community-made port of ink, inkle's narrative scripting language.

local Compiler = require("@self/compiler/Compiler")
local HostValues = require("@self/HostValues")
local InkList = require("@self/InkList")
local Story = require("@self/Story")

export type Compiler = Compiler.Compiler
export type CompilerOptions = Compiler.Options
export type Story = Story.Story
export type Choice = Story.Choice
export type ErrorType = Story.ErrorType
export type ErrorHandler = Story.ErrorHandler
export type VariableObserver = Story.VariableObserver
export type ExternalFunction = Story.ExternalFunction
export type InkList = InkList.InkList
export type InkListItem = InkList.InkListItem
export type TypedNumber = HostValues.TypedNumber

return table.freeze({
	Compiler = table.freeze({ new = Compiler.new }),
	Story = table.freeze({ new = Story.new }),
	InkList = table.freeze({ new = InkList.new, FromString = InkList.FromString, is = InkList.is }),

	-- Make a number an ink float or integer, whatever its value is. By default
	-- whole numbers are integers.
	float = HostValues.float,
	int = HostValues.int,
})
