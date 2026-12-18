--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Attach unmodified release models to a disposable test place, never to the plugin.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local args = process.args
assert(#args == 3, "Expected a test place, v0.1.0 release directory and output path")
assert(not fs.isFile(args[3]), "Choose a new test place path")
local place = roblox.deserializePlace(fs.readFile(args[1]))
local storage = place:GetService("ServerStorage")
assert(
	storage:FindFirstChild("CheckLibraries") and storage:FindFirstChild("CheckSetup"),
	"Build tests/overwrite.project.json first"
)
local fixtures = roblox.Instance.new("Folder")
fixtures.Name = "Release010"
fixtures.Parent = storage.Kit
for name, hash in
	{
		ink = "656e997ca41003e62234e5515cf014c4dcd3cfd85b2c4160fd7f35085a9df648",
		InkRoblox = "1b6e12a94be69c043829cc4b0e8e9a6fb2f2bb6be2b0fd93a674b02e1ba1af46",
	}
do
	local bytes = fs.readFile(args[2] .. "/" .. name .. ".rbxm")
	assert(
		serde.hash("sha256", bytes) == hash,
		"Expected the published " .. name .. " v0.1.0 model"
	)
	local model = roblox.deserializeModel(bytes)[1]
	assert(model.Name == name, "Unexpected model name")
	model.Parent = fixtures
end
fs.writeFile(args[3], roblox.serializePlace(place))
print("Added both verified v0.1.0 models to " .. args[3])
