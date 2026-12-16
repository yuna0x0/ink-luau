--!strict

-- Runs the tests inside Roblox. Returned as a function, so that the server
-- script of the test place and tools/studio.luau can both use it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local spec = require("./spec")

return function(): (number, { string })
	local library = ReplicatedStorage:WaitForChild("ink") :: any
	return spec({
		ink = require(library),
		Numbers = require(library.Numbers),
		SeededRandom = require(library.SeededRandom),
		SimpleJson = require(library.SimpleJson),
		Text = require(library.Text),
	})
end
