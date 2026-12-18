--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Verify the bundled libraries and starter against the actual Rojo model.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Language = require("../../plugin/core/Language")
local Dependencies = require("../../plugin/core/Dependencies")
local kit = roblox.deserializeModel(fs.readFile(process.args[1] or "InkStudio.rbxm"))[1]
local services = {
	EncodingService = {
		ComputeStringHash = function(_, text)
			local digest = serde.hash("sha256", text)
			return (
				string.gsub(digest, "..", function(pair)
					return string.char(tonumber(pair, 16))
				end)
			)
		end,
	},
}
local libs = luau.load(kit.Libraries.Source, {
	environment = {
		script = kit.Libraries,
		require = function(module)
			if module == kit.core.Language then
				return Language
			end
			if module == kit.core.Dependencies then
				return Dependencies
			end
			assert(
				module == kit.core.Language or module == kit.LibraryHealth,
				"Unknown plugin dependency"
			)
			return {}
		end,
		game = {
			GetService = function(_, name)
				return services[name]
			end,
		},
		Enum = { HashAlgorithm = { Sha256 = "sha256" } },
	},
})()

-- Tour art belongs to the plugin. The libraries ship separately.
local images = kit.TourImages
local function screenshot(name)
	local item = images:FindFirstChild(name)
	assert(item and item:IsA("StringValue"), "Missing tutorial image " .. name)
	assert(string.match(item.Value, "^KLUv/[A-Za-z0-9+/=]+%s*$"), "Invalid Zstandard data " .. name)
end
screenshot("character")
for _, language in kit.core.languages:GetChildren() do
	screenshot(language.Name .. "-story")
	screenshot(language.Name .. "-play")
end
assert(
	#images:GetChildren() == 1 + 2 * #kit.core.languages:GetChildren(),
	"Unexpected tutorial image count"
)
assert(not kit.InkRoblox:FindFirstChild("TourImages", true), "Tutorial art in InkRoblox")

for _, name in { "PlaceSetup", "SetupDialog", "RemovalTree", "StarterRemoval" } do
	local module = kit:FindFirstChild(name)
	assert(module and module:IsA("ModuleScript"), "Missing starter module " .. name)
end

local function attribute(project: string, key: string): string
	local data = serde.decode("json", fs.readFile(project .. ".project.json"))
	local value = data.tree["$attributes"][key]
	assert(type(value) == "string" and value ~= "", "Missing " .. key .. " in " .. project)
	return value
end

local version = serde.decode("json", fs.readFile("package.json")).version
local editorVersion = attribute("plugin", "InkVersion")
local templateVersion = attribute("starter", "InkTemplateVersion")
assert(libs.latest == version, "Library target differs from the package version")
assert(
	kit:GetAttribute("InkLibrary") == "InkStudio"
		and kit:GetAttribute("InkVersion") == editorVersion,
	"Wrong editor version"
)
assert(kit.Starter:GetAttribute("InkTemplateVersion") == templateVersion, "Wrong template version")
local starter = kit.Starter.Server
assert(
	starter:GetAttribute("InkStoryLinks") == 2 and not starter:GetAttribute("InkMainDetached"),
	"Starter link format"
)
local debugger = libs.create("InkDebugger")
assert(
	debugger:GetAttribute("InkDebug") == "Off"
		and debugger.Panel.Disabled
		and debugger.Policy:IsA("ModuleScript"),
	"Expected a disabled panel and a policy"
)
assert(
	not starter:FindFirstChild("Inspector")
		and not kit.InkRoblox:FindFirstChild("InkDebugger", true),
	"Duplicate debugger"
)
assert(kit.InkDebugger:GetAttribute("InkVersion") == version, "Debugger version")
for key, value in kit.InkDebugger.Panel:GetAttributes() do
	assert(Language.all.en[key] == value, key)
end
assert(
	kit.Starter.Client.Disabled and kit.Starter.Server.Disabled,
	"Starter must be inactive in the plugin"
)
assert(
	kit.Starter.Client:GetAttribute("DisableResetDuringDialogue") == false,
	"Reset must stay enabled by default"
)
assert(not kit:FindFirstChild("ink"), "The plugin packs two ink runtimes")
assert(
	kit.InkRoblox:GetAttribute("InkVersion") == version
		and kit.InkRoblox.ink:GetAttribute("InkVersion") == version,
	"Wrong library version"
)
assert(not kit:FindFirstChild("Previous"), "Old libraries must not ship in the plugin")
if process.args[2] then
	local models = roblox.deserializeModel(fs.readFile(process.args[2]))
	local exported = models[1]
	assert(#models == 1 and exported.Name == "InkDebugger", "Unexpected debugger export")
	local function compare(actual, bundled)
		assert(
			actual.ClassName == bundled.ClassName and actual.Source == bundled.Source,
			actual.Name
		)
		assert(#actual:GetChildren() == #bundled:GetChildren(), actual.Name)
		for key, value in bundled:GetAttributes() do
			assert(actual:GetAttribute(key) == value, key)
		end
		if bundled:IsA("LocalScript") then
			assert(actual.Disabled, "The panel must be disabled on the server")
		end
		for _, child in bundled:GetChildren() do
			compare(assert(actual:FindFirstChild(child.Name), child.Name), child)
		end
	end
	compare(exported, kit.InkDebugger)
end
local library = libs.create("InkRoblox")
local runtime = libs.create("ink")
for _, item in { library, library.ink, runtime, debugger } do
	assert(
		item:GetAttribute("InkVersion") == version and item:GetAttribute("InkManaged") == true,
		"Missing or incorrect ownership metadata"
	)
end
assert(library.ink.Source == runtime.Source, "Different bundled runtime")
assert(
	library.Interaction:IsA("ModuleScript") and runtime.Compatibility:IsA("ModuleScript"),
	"Missing bundled modules"
)
print(`Verified InkStudio {editorVersion}, libraries {version}, starter {templateVersion}`)
