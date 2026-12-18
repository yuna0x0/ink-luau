--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- The sizes of the dialogue for any screen.
--
-- The view is drawn in units of a text size of 28, and `scale` is for a
-- UIScale. Text is at least 22 pixels, and grows with the screen: 28 at 1080p,
-- 35 there on a TV.

export type Layout = {
	scale: number,
	-- All other values are in units.
	margin: number,
	width: number,
	height: number,
	choicesWidth: number,
	choicesHeight: number,
	-- Between the box and the choices
	gap: number,
	-- Height of a button that a finger can hit
	button: number,
	-- Whether the content is larger than its place
	textScrolls: boolean,
	choicesScroll: boolean,
}

local Layout = {}

Layout.TEXT = 28
Layout.LINE_HEIGHT = 1.25
Layout.MARGIN = 14
Layout.PADDING_X = 28
Layout.PADDING_Y = 22
-- The column of the ▼
Layout.MARK = 24
-- How far the name is above the box
Layout.NAME = 20

-- About 60 Latin characters or 27 Chinese ones in a line
local TEXT_WIDTH = 27 * Layout.TEXT
local CHOICES_WIDTH = 480
local LINES = 3
local TOUCH_PIXELS = 44

-- Screen size in pixels without the parts that Roblox or the device covers.
-- `text` and `choices` are the heights of the content in units. `far` is for a
-- screen across the room.
function Layout.compute(
	screenWidth: number,
	screenHeight: number,
	text: number,
	choices: number,
	far: boolean
): Layout
	local pixels = math.clamp(screenHeight * 0.0275, 22, 64)
	if far then
		pixels *= 1.25
	end
	-- A narrow window needs smaller text, not longer columns of single words.
	local scale = math.min(pixels / Layout.TEXT, screenWidth / 300)
	-- Some TVs do not show the edges of the picture.
	local margin = if far
		then math.max(Layout.MARGIN, 0.05 * screenHeight / scale)
		else Layout.MARGIN
	local screen = screenHeight / scale - 2 * margin
	local width =
		math.min(screenWidth / scale - 2 * margin, TEXT_WIDTH + 2 * Layout.PADDING_X + Layout.MARK)
	-- The choices are at the right, or above the whole box if that is narrow.
	local narrow = width < CHOICES_WIDTH * 1.4
	local gap = if narrow then Layout.NAME + 8 else 12

	-- With the same height for most lines, the box does not move while reading.
	-- A phone in landscape has no room for that.
	local lines = if screen > 480 then LINES else 1
	local wanted = math.max(text, lines * Layout.TEXT * Layout.LINE_HEIGHT) + 2 * Layout.PADDING_Y
	local height = math.min(wanted, (screen - Layout.NAME) * 0.6)
	local room = screen - height - gap
	return {
		scale = scale,
		margin = margin,
		width = math.max(1, width),
		height = math.max(1, height),
		choicesWidth = math.max(1, if narrow then width else CHOICES_WIDTH),
		choicesHeight = math.max(1, math.min(choices, room)),
		gap = gap,
		button = math.max(TOUCH_PIXELS / scale, 52),
		textScrolls = wanted > height + 0.5,
		choicesScroll = choices > room + 0.5,
	}
end

return Layout
