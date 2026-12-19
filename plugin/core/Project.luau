--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local Editing = require("./Editing")
local Encoding = require("./Encoding")
local Language = require("./Language")

local Project = {}

export type Files = { [string]: string }
export type Snapshot = { files: Files, main: string, read name: string? }
export type Diagnostic = { file: string, line: number, message: string, severity: string }
export type Result = { story: any, diagnostics: { Diagnostic }, json: string? }

-- Studio's byte classes can match part of a UTF-8 character. Trim only
-- ASCII whitespace and check control characters as whole code points.
function Project.trimName(name: string): string
	return string.match(name, "^[ \9-\13]*(.-)[ \9-\13]*$") or ""
end

-- The same path and control character rules apply to projects and their files.
function Project.validName(name: string): boolean
	if name == "" or not utf8.len(name) or string.find(name, "[/\\]") then
		return false
	end
	for _, point in utf8.codes(name) do
		if point < 32 or (point >= 127 and point <= 159) then
			return false
		end
	end
	return true
end

-- Only an actual project name belongs in the rename and first-save fields.
function Project.nameInput(name: string?): string
	return if name and Project.trimName(name) ~= "" then name else ""
end

-- Keep the name before the first unsaved rename. An empty name represents
-- an unnamed project, while nil means the name has not changed.
function Project.renameOrigin(original: string?, current: string?, target: string): string?
	local before = original or Project.nameInput(current)
	return if before == target then nil else before
end

-- Untitled is a display label, never a suggested folder name.
function Project.title(name: string?): string
	local input = Project.nameInput(name)
	return if input == "" then Language.text("untitled") else input
end

Project.example = [[VAR tickets = 2
-> pier

=== pier ===
The last ferry is boarding. # dusk
* [Show a ticket]
    ~ tickets -= 1
    You step aboard. # crossing
    You have {tickets} ticket left.
* [Stay on the pier]
    The ferry slips into the fog.
- -> END
]]

-- Instance.Name truncates at 100 bytes, even inside a UTF-8 sequence.
function Project.checkName(name: string)
	if not Project.validName(name) then
		error(Language.text("badName"), 0)
	end
	if #name > 100 then
		error(Language.text("nameLimit"), 0)
	end
	if not string.match(string.lower(name), "%.ink$") then
		error(Language.text("expectedInk"), 0)
	end
	if string.lower(name) == ".ink" then
		error(Language.text("badName"), 0)
	end
end

-- Source text as the editor holds it: UTF-8 without a byte order mark, with
-- "\n" between lines. UTF-16 and UTF-32 with a byte order mark are converted.
-- Other bytes are refused by name, because they cannot be shown or compiled.
function Project.text(name: string, bytes: string): string
	local text = Encoding.decode(bytes)
	if not text or string.find(text, "\0", 1, true) then
		error(Language.text("utf8", { name = name }), 0)
	end
	return Editing.breaks(text)
end

function Project.fromFiles(list: { { name: string, text: string } }): (Files, string)
	local files: Files = {}
	local main = ""
	for _, file in list do
		local name = file.name
		Project.checkName(name)
		if files[name] then
			error(Language.text("duplicate", { name = name }), 0)
		end
		files[name] = Project.text(name, file.text)
		if main == "" or name == "main.ink" then
			main = name
		end
	end
	if main == "" then
		error(Language.text("selectFile"), 0)
	end
	return files, main
end

-- The name of a file as typed by the user. `previous` is the name it has now.
function Project.filename(files: Files, text: string, previous: string?): string
	local name = Project.trimName(text)
	if previous and name == string.sub(previous, 1, -5) then
		Project.checkName(previous)
		return previous
	end
	if not string.match(string.lower(name), "%.ink$") then
		if string.find(name, ".", 1, true) then
			error(Language.text("expectedInk"), 0)
		end
		name ..= if previous then string.sub(previous, -4) else ".ink"
	end
	Project.checkName(name)
	if string.find(name, "['\"]") then
		error(Language.text("badName"), 0)
	end
	if string.match(string.lower(name), "%.ink%.ink$") then
		error(Language.text("expectedInk"), 0)
	end
	if files[name] and name ~= previous then
		error(Language.text("duplicate", { name = name }), 0)
	end
	return name
end

-- Passes the lines that include `name` to `change`, which returns the new line,
-- or nil to leave it out. Returns the files with another text.
local function includes(files: Files, name: string, change: (string, string) -> string?): Files
	local changed: Files = {}
	for file, text in files do
		local lines = {}
		local found = false
		for _, line in string.split(text, "\n") do
			local code = string.match(line, "^(.-)%s*//") or line
			local head, path = string.match(code, "^(%s*INCLUDE%s+)(.-)%s*$")
			local base = path and string.match(path, "[^/\\]+$")
			if head and path and base == name then
				found = true
				local folder = string.sub(path, 1, #path - #name)
				local new = change(head .. folder, string.sub(line, #head + #path + 1))
				if new then
					table.insert(lines, new)
				end
			else
				table.insert(lines, line)
			end
		end
		if found then
			changed[file] = table.concat(lines, "\n")
		end
	end
	return changed
end

-- Adds an empty file and includes it in the main file, because ink compiles
-- only files that are included.
function Project.add(files: Files, main: string, name: string): Files
	local lines = string.split(files[main], "\n")
	local row = 1
	for i, line in lines do
		if string.match(line, "^%s*INCLUDE%s") then
			row = i + 1
		end
	end
	table.insert(lines, row, "INCLUDE " .. name)
	local result = table.clone(files)
	result[main] = table.concat(lines, "\n")
	result[name] = ""
	return result
end

-- Also changes the lines that include the file.
function Project.rename(files: Files, old: string, new: string): Files
	local result = table.clone(files)
	for file, text in
		includes(files, old, function(before, after)
			return before .. new .. after
		end)
	do
		result[file] = text
	end
	local text = result[old]
	result[old] = nil
	result[new] = text
	return result
end

-- Select the new entry point in the same operation as removing the old one.
-- An empty entry point means that the last file closed the project.
function Project.remove(
	files: Files,
	name: string,
	main: string,
	replacement: string?
): (Files, string)
	assert(files[main] and files[name], "Missing ink file")
	local result = table.clone(files)
	for file, text in
		includes(files, name, function()
			return nil
		end)
	do
		result[file] = text
	end
	result[name] = nil
	if not next(result) then
		return result, ""
	end
	if main == name then
		assert(replacement and result[replacement], "Choose a remaining ink file")
		main = replacement
	end
	return result, main
end

-- Combine one edit with the last saved sources. A rename also changes references.
function Project.fileSnapshot(
	saved: Files,
	working: Files,
	names: { [string]: string },
	filename: string
): Files?
	if not working[filename] or (saved[filename] and names[filename] ~= filename) then
		return nil
	end
	for original, current in names do
		if current == filename and original ~= filename then
			return nil
		end
	end
	local snapshot = table.clone(saved)
	snapshot[filename] = working[filename]
	return snapshot
end

-- Project metadata can change without any individual source changing.
function Project.matches(saved: Files, working: Files): boolean
	for name, text in saved do
		if working[name] ~= text then
			return false
		end
	end
	for name in working do
		if not saved[name] then
			return false
		end
	end
	return true
end

-- An empty target removes a new file. A missing target means there is
-- nothing to restore, or restoring one file would overwrite another.
function Project.discardTarget(
	saved: Snapshot,
	working: Files,
	names: { [string]: string },
	main: string,
	file: string
): string?
	if not working[file] then
		return nil
	end
	for original, current in names do
		if current == file then
			if original == file then
				return if saved.files[file] ~= working[file] then file else nil
			end
			return if saved.files[original] and not working[original] then original else nil
		end
	end
	if saved.files[file] then
		-- A deleted file was recreated, or its old name is in use after a rename.
		return if names[file] == "" and working[file] ~= saved.files[file] then file else nil
	end
	local entry = names[saved.main]
	if file == main and (not entry or not working[entry] or entry == file) then
		return nil
	end
	return ""
end

-- Restore a reviewed file and its INCLUDE references. Removing a new main
-- file requires the previous entry point to still be available.
function Project.discardFile(
	saved: Snapshot,
	working: Files,
	names: { [string]: string },
	main: string,
	file: string
): (Files?, string)
	local target = Project.discardTarget(saved, working, names, main, file)
	if not target then
		return nil, main
	elseif target == "" then
		return Project.remove(working, file, main, names[saved.main])
	end
	local restored = if target == file
		then table.clone(working)
		else Project.rename(working, file, target)
	restored[target] = saved.files[target]
	return restored, if file == main then target else main
end

-- Follow place history for unchanged files. A concurrent edit of the same
-- file needs explicit review, including a removal or a conflicting addition.
function Project.reconcile(saved: Files, working: Files, restored: Files): Files?
	local merged = table.clone(working)
	for name, text in saved do
		if working[name] == text then
			merged[name] = restored[name]
		elseif restored[name] ~= text and working[name] ~= restored[name] then
			return nil
		end
	end
	for name, text in restored do
		if not saved[name] then
			if working[name] and working[name] ~= text then
				return nil
			end
			merged[name] = text
		end
	end
	return merged
end

-- Imported files expose their names, not their original filesystem paths.
-- Only resolve names in this project. Do not load modules or read the disk.
function Project.compile(
	ink: any,
	files: Files,
	main: string,
	loaded: { [string]: boolean }?
): Result
	local diagnostics: { Diagnostic } = {}
	local function report(message: string, severity: string)
		local file, line, body = string.match(message, "^%u+: '(.-)' line (%d+): (.*)")
		table.insert(diagnostics, {
			file = file or main,
			line = tonumber(line) or 1,
			message = body or message,
			severity = severity,
		})
	end
	local compiler = ink.Compiler.new(files[main], {
		sourceFilename = main,
		errorHandler = report,
		fileHandler = {
			ResolveInkFilename = function(_, name: string)
				return if files[name] then name else string.match(name, "[^/\\]+$") or name
			end,
			LoadInkFileContents = function(_, path: string)
				if loaded and files[path] then
					loaded[path] = true
				end
				return files[path]
			end,
		},
	})
	local story = compiler:Compile()
	return { story = story, json = if story then story:ToJson() else nil, diagnostics = diagnostics }
end

-- Compile only the candidate files. Unreferenced sources can indicate the wrong entry.
function Project.inspect(ink: any, files: Files, main: string): (string, string)
	local loaded = { [main] = true }
	local result = Project.compile(ink, files, main, loaded)
	local issue = result.diagnostics[1]
	for _, diagnostic in result.diagnostics do
		if diagnostic.severity == "Error" then
			issue = diagnostic
			break
		end
	end
	if issue then
		return `{issue.file}:{issue.line}   {issue.message}`,
			if result.story then "warning" else "error"
	end
	if not result.story then
		return Language.text("failed"), "error"
	end
	local unused = 0
	for file in files do
		if not loaded[file] then
			unused += 1
		end
	end
	if unused > 0 then
		return Language.text("notIncluded", { count = unused }), "warning"
	end
	return Language.text("ready"), "success"
end

-- Leave room below the StringValue limit and keep every part valid UTF-8.
function Project.chunks(text: string): { string }
	local chunks = {}
	local pos = 1
	repeat
		local stop = math.min(#text + 1, pos + 180000)
		while stop <= #text and bit32.band(string.byte(text, stop), 192) == 128 do
			stop -= 1
		end
		table.insert(chunks, string.sub(text, pos, stop - 1))
		pos = stop
	until pos > #text
	return chunks
end

return Project
