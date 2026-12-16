--!strict

local Data = require("./LogoData")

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

return Logo
