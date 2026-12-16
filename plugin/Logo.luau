--!strict

local AssetService = game:GetService("AssetService")
local Pixels = require(script.Parent.core.Logo)
local Theme = require(script.Parent.Theme)

-- The fills of the two logo files: "black" is for dark backgrounds.
local variants = {
	[true] = { { 242, 242, 242 }, { 51, 51, 51 } },
	[false] = { { 51, 51, 51 }, { 255, 255, 255 } },
}
local images: { [boolean]: Content } = {}

local Logo = {}

-- Nil if Studio cannot create the image. The callers then show text.
function Logo.get(): Content?
	local dark = Theme.dark
	if not images[dark] then
		local ok, result = pcall(function()
			local size = Vector2.one * Pixels.size
			local image = AssetService:CreateEditableImage({ Size = size })
			image:WritePixelsBuffer(
				Vector2.zero,
				size,
				Pixels.pixels(variants[dark][1], variants[dark][2])
			)
			return Content.fromObject(image)
		end)
		if not ok then
			warn("ink: the logo could not be drawn: " .. tostring(result))
			return nil
		end
		images[dark] = result
	end
	return images[dark]
end

return Logo
