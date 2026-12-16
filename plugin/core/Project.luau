--!strict

local Language = require("./Language")

local Project = {}

export type Files = { [string]: string }
export type Diagnostic = { file: string, line: number, message: string, severity: string }
export type Result = { story: any, diagnostics: { Diagnostic }, json: string? }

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

function Project.fromFiles(list: { { name: string, text: string } }): (Files, string)
	local files: Files = {}
	local main = ""
	for _, file in list do
		local name = file.name
		if not string.match(string.lower(name), "%.ink$") then
			error(Language.text("expectedInk"), 0)
		end
		if files[name] then
			error(Language.text("duplicate", { name = name }), 0)
		end
		if not utf8.len(file.text) or string.find(file.text, "\0", 1, true) then
			error(Language.text("utf8", { name = name }), 0)
		end
		files[name] = string.gsub(string.gsub(file.text, "^\239\187\191", ""), "\r\n?", "\n")
		if main == "" or name == "main.ink" then
			main = name
		end
	end
	if main == "" then
		error(Language.text("selectFile"), 0)
	end
	return files, main
end

-- Imported files expose their names, not their original filesystem paths.
-- Only resolve names in this project. Do not load modules or read the disk.
function Project.compile(ink: any, files: Files, main: string): Result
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
				return files[path]
			end,
		},
	})
	local story = compiler:Compile()
	return { story = story, json = if story then story:ToJson() else nil, diagnostics = diagnostics }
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
