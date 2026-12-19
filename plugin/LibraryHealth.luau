--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Encoding = game:GetService("EncodingService")
local Editor = game:GetService("ScriptEditorService")
local Health = {}

export type Report = {
	missing: string?,
	conflict: string?,
	changed: number,
	key: string,
	repairable: boolean,
	-- The tree equals the target and holds nothing that blocks a repair.
	same: boolean,
	scripts: { [Instance]: boolean },
}

-- Studio's place history tracks parenting, but ignores edits to Script.Source.
local function replaceModule(
	scriptObject: ModuleScript | LocalScript,
	source: string
): ModuleScript | LocalScript
	local copy = scriptObject:Clone()
	copy:ClearAllChildren()
	copy.Source = source
	return copy
end

local function visitTree(
	root: Instance,
	target: Instance,
	replacements: { [Instance]: Instance }?
): Report
	local report: Report = { changed = 0, key = "", repairable = true, same = false, scripts = {} }
	local parts = {}
	local allowedPanel: Instance?
	local function field(text: string)
		table.insert(parts, tostring(#text) .. ":" .. text)
	end
	local function visit(actual: Instance, expected: Instance, path: string)
		if actual.ClassName ~= expected.ClassName then
			report.conflict = path
			report.repairable = false
			return
		end
		field(path)
		if actual:IsA("ModuleScript") or actual:IsA("LocalScript") then
			if actual:IsA("LocalScript") then
				if actual.Enabled or expected.Name ~= "Panel" or expected.Parent ~= target then
					report.conflict, report.repairable = path, false
					return
				end
				allowedPanel = actual
			end
			local code = Editor:GetEditorSource(actual)
			field(code)
			if not string.find(code, "%S") then
				report.missing = path
			end
			local original = if expected:IsA("LocalScript")
				then expected.Source
				else (expected :: ModuleScript).Source
			if string.gsub(code, "\r\n", "\n") ~= string.gsub(original, "\r\n", "\n") then
				report.changed += 1
				report.scripts[actual] = true
				if Editor:FindScriptDocument(actual) or code ~= actual.Source then
					report.repairable = false
				elseif replacements then
					local copy = replaceModule(actual, original)
					local parent = assert(actual.Parent)
					copy.Parent = replacements[parent] or parent
					replacements[actual] = copy
					if actual:IsA("LocalScript") then
						allowedPanel = copy
					end
				end
			end
		elseif actual:IsA("StringValue") then
			local original = (expected :: StringValue).Value
			field(actual.Value)
			if actual.Value ~= original then
				report.changed += 1
				if replacements then
					actual.Value = original
				end
			end
		end
		local children = {}
		for _, child in actual:GetChildren() do
			if children[child.Name] then
				report.conflict = path .. " > " .. child.Name
				report.repairable = false
			end
			children[child.Name] = child
		end
		for _, child in expected:GetChildren() do
			local item = children[child.Name]
			local at = path .. " > " .. child.Name
			if not item then
				report.missing = at
				report.changed += 1
				field("missing:" .. at)
				if replacements then
					local copy = child:Clone()
					copy.Parent = replacements[actual] or actual
					if
						copy:IsA("LocalScript")
						and not copy.Enabled
						and child.Name == "Panel"
						and child.Parent == target
					then
						allowedPanel = copy
					end
				end
			else
				visit(item, child, at)
			end
		end
		-- Keep a replaced child on its original parent when both change. Studio
		-- cannot undo moving the child twice in the same recording.
		local copy = replacements and replacements[actual]
		if replacements and copy then
			for _, child in actual:GetChildren() do
				if not replacements[child] then
					child.Parent = copy
				end
			end
			if not replacements[assert(actual.Parent)] then
				actual.Parent = nil
			end
		end
	end
	visit(root, target, root.Name)
	local result = if replacements then replacements[root] or root else root
	for _, item in result:GetDescendants() do
		if not item.Archivable or (item:IsA("BaseScript") and item ~= allowedPanel) then
			report.repairable = false
		end
	end
	report.key = Encoding:ComputeStringHash(table.concat(parts), Enum.HashAlgorithm.Sha256)
	local sound = report.repairable and root.Archivable
	report.same = sound and report.changed == 0 and not report.missing
	report.repairable = sound and report.changed > 0
	return report
end

-- Inspect shape and source without requiring a single module from the place.
function Health.check(root: Instance, target: Instance): Report
	return visitTree(root, target, nil)
end

-- Replace changed scripts only. Keep unchanged children and their Studio identities.
function Health.apply(root: Instance, target: Instance): (Instance, { [Instance]: Instance })
	local replacements = {} :: { [Instance]: Instance }
	local report = visitTree(root, target, replacements)
	assert(report.repairable)
	local updated = replacements[root] or root
	assert(Health.check(updated, target).changed == 0)
	return updated, replacements
end

-- Preserve the original tree in non-running storage before a restore.
function Health.backup(root: Instance)
	local backup = root:Clone()
	assert(backup and #backup:GetDescendants() == #root:GetDescendants())
	backup:SetAttribute("InkBackup", true)
	local storage = game:GetService("ServerStorage")
	local base = (if #root.Name <= 72 then root.Name else "Ink") .. "_Backup"
	local name = base
	local suffix = 1
	while storage:FindFirstChild(name) do
		suffix += 1
		name = base .. tostring(suffix)
	end
	backup.Name = name
	backup.Parent = storage
end

return Health
