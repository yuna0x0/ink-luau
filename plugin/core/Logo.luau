--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Data = require("./LogoData")
local Cat = require("./CatData")

local Logo = { size = Data.size }

export type RGB = { number }

-- RGBA bytes for EditableImage:WritePixelsBuffer. Transparent pixels keep the
-- card color, so that scaling does not darken the edges.
function Logo.pixels(card: RGB, lettering: RGB): buffer
	local size = Data.size
	local out = buffer.create(size * size * 4)
	for y = 1, size do
		for x = 1, size do
			local opacity = tonumber(string.sub(Data.opacity[y], x, x), 16) :: number
			local mix = (tonumber(string.sub(Data.lettering[y], x, x), 16) :: number) / 15
			local at = ((y - 1) * size + x - 1) * 4
			for i = 1, 3 do
				buffer.writeu8(
					out,
					at + i - 1,
					math.round(card[i] + (lettering[i] - card[i]) * mix)
				)
			end
			buffer.writeu8(out, at + 3, opacity * 17)
		end
	end
	return out
end

-- A white alpha mask for the themed empty editor watermark.
function Logo.cat(): (buffer, number, number)
	local out = buffer.create(Cat.width * Cat.height * 4)
	local offset = 0
	for count, alpha in string.gmatch(Cat.runs, "(%x%x)(%x%x)") do
		local pixel = 0xFFFFFF + (tonumber(alpha, 16) :: number) * 0x1000000
		for _ = 1, tonumber(count, 16) :: number do
			buffer.writeu32(out, offset, pixel)
			offset += 4
		end
	end
	assert(offset == buffer.len(out), "Incomplete cat mask")
	return out, Cat.width, Cat.height
end

return Logo
