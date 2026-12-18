--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

-- Test the actual package trees with InkStudio's scanner without running place code.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local args = require("@lune/process").args
local roblox = require("@lune/roblox")
local kit = roblox.deserializeModel(fs.readFile(args[1]))[1]
local version = serde.decode("json", fs.readFile("package.json")).version

-- Lune has no Studio script documents. Read the saved source for the health check.
local editor = {
	GetEditorSource = function(_, item)
		return item.Source
	end,
	FindScriptDocument = function()
		return nil
	end,
}
roblox.implementMethod("ScriptEditorService", "GetEditorSource", editor.GetEditorSource)
local encoding = {
	ComputeStringHash = function(_, text)
		return serde.hash("sha256", text)
	end,
}
local health = luau.load(kit.LibraryHealth.Source, {
	environment = {
		Enum = { HashAlgorithm = { Sha256 = "sha256" } },
		game = {
			GetService = function(_, name)
				return if name == "ScriptEditorService" then editor else encoding
			end,
		},
	},
})()

local function check(file, count)
	local place = roblox.deserializePlace(fs.readFile(file))
	local scripts = place:GetService("ServerScriptService")
	local shared = place:GetService("ReplicatedStorage")
	local source = kit.Libraries.Source
	local loadLibrary = luau.load(source, {
		environment = {
			game = place,
			script = kit.Libraries,
			require = function(module)
				return if module == kit.LibraryHealth then health else {}
			end,
		},
	})
	local libs = loadLibrary()
	assert(libs.latest == version, "Wrong library target for the registry packages")
	local found = {}
	local sources = 0
	local totals = { ink = 0, InkRoblox = 0, InkDebugger = 0 }
	for _, item in place:GetDescendants() do
		if item:IsA("LuaSourceContainer") then
			if
				item.Source == kit.InkDebugger.Source
				or item.Source == kit.InkDebugger.Panel.Source
				or item.Source == kit.InkDebugger.Policy.Source
			then
				sources += 1
				assert(item:IsDescendantOf(scripts), "Replicated debugger")
			end
		end
	end
	assert(sources == 3 * count, "Unexpected debugger source count")
	for _, entry in libs.scan() do
		assert(entry.state == "external" and not entry.bundled, entry.path)
		assert(entry.manager and entry.version == version, entry.path)
		assert(
			not libs.canUpdate(entry) and not entry.repairable and not libs.debugMode(entry.root),
			entry.path
		)
		local root = entry.root
		if entry.kind == "InkDebugger" then
			assert(
				root:IsDescendantOf(scripts)
					and root.Panel.Disabled
					and root:GetAttribute("InkDebug") == "Off",
				entry.path
			)
		else
			assert(root:IsDescendantOf(shared), entry.path)
		end
		if count == 1 and entry.kind == "InkRoblox" then
			local adapter = luau.load(root.ink.Source, {
				environment = {
					script = root.ink,
					require = function(item)
						return item
					end,
				},
			})
			local runtime = adapter()
			assert(runtime:GetAttribute("InkLibrary") == "ink", "Wrong npm runtime")
			runtime:SetAttribute("InkVersion", "0.1.0")
			assert(not pcall(adapter), "Accepted mismatched npm versions")
			runtime:SetAttribute("InkVersion", version)
		end
		totals[entry.kind] += 1
		found[entry.manager] = true
	end
	for kind, n in totals do
		assert(n == count, kind .. " count " .. n)
	end
	if count == 2 then
		assert(found.pesde and found.Wally, "Missing Wally or pesde ownership")
	else
		assert(found.npm and found["npm / roblox-ts"], "Missing npm ownership")
	end
	local custom = libs.create("InkRoblox")
	custom.Name = "QuestDialogue"
	custom:SetAttribute("InkCustom", true)
	custom.Server.Source ..= "\n-- Local extension"
	custom.Parent = shared
	local external, customized = 0, 0
	for _, entry in libs.scan() do
		assert(not libs.canUpdate(entry), entry.path)
		if entry.root == custom or entry.root == custom.ink then
			assert(entry.state == "custom" and entry.custom, entry.path .. " " .. entry.state)
			if entry.root == custom then
				assert(entry.health and entry.health.changed == 1, entry.path)
			end
			customized += 1
		else
			assert(entry.state == "external" and not entry.repairable, entry.path)
			external += 1
		end
	end
	assert(customized == 2 and external == count * 3, "Mixed ownership")
	custom:Destroy()
	local bundled = libs.create("InkRoblox")
	bundled.Parent = shared
	local current = 0
	for _, entry in libs.scan() do
		if entry.root == bundled or entry.root == bundled.ink then
			assert(entry.state == "managed" and entry.version == version, entry.path)
			assert(not libs.canUpdate(entry) and not entry.repairable, entry.path)
			current += 1
		end
	end
	assert(current == 2, "Missing managed library or runtime")
	bundled:Destroy()
	print("Verified package ownership and placement in " .. file)
end

check(args[2], 2)
-- Keep testing a different editor version even when the release numbers coincide.
kit:SetAttribute("InkVersion", "99.0.0")
check(args[3], 1)
