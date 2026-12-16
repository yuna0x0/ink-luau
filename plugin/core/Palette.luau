--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Colors that Studio themes do not supply. Each one is read against the script
-- editor's background and current line, so the tests check its contrast there.
export type Palette = {
	muted: string,
	dim: string,
	success: string,
	warning: string,
	error: string,
	danger: string,
	dangerHover: string,
	dangerText: string,
	syntax: { [string]: string },
}

local dark: Palette = {
	muted = "B4B8C6",
	dim = "9CA1B4",
	success = "77DDCA",
	warning = "F6BC75",
	error = "FF989C",
	danger = "D1242F",
	dangerHover = "B31B25",
	dangerText = "FFFFFF",
	syntax = {
		comment = "A0A9BD",
		knot = "77DDCA",
		choice = "F6BC75",
		tag = "A6B5FB",
		keyword = "D1A6FC",
		variable = "88C7FF",
		divert = "77DDCA",
		string = "EDC58C",
	},
}

local light: Palette = {
	muted = "4F5565",
	dim = "636878",
	success = "0A6B55",
	warning = "94480A",
	error = "BF1D16",
	danger = "D1242F",
	dangerHover = "B31B25",
	dangerText = "FFFFFF",
	syntax = {
		comment = "5F6577",
		knot = "0A6B62",
		choice = "94480A",
		tag = "4A51B5",
		keyword = "7A2BB0",
		variable = "0A5AA8",
		divert = "0A6B62",
		string = "7A4B00",
	},
}

return { dark = dark, light = light }
