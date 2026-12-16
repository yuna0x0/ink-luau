--!strict

local harness = require("./harness")
local Editor = require("../plugin/core/Editor")
local Language = require("../plugin/core/Language")
local Logo = require("../plugin/core/Logo")
local Palette = require("../plugin/core/Palette")
local Project = require("../plugin/core/Project")
local Preview = require("../plugin/core/Preview")

return function(ink: any, t: harness.Harness)
	local function play(source: string, replay: { Preview.Step }?): Preview.Session
		local result = Project.compile(ink, { ["main.ink"] = source }, "main.ink")
		local session = Preview.start(result.story, replay)
		while session.busy do
			Preview.tick(session)
		end
		return session
	end

	t.test("editor: highlighting stays local and escapes rich text", function()
		local doc = Editor.scan("== west\n* <b>&\n~ temp x = {")
		t.equal(assert(doc.rows[1].symbol, "missing knot").kind, "Knot")
		t.equal(string.find(doc.rows[2].rich, "&lt;b&gt;&amp;", 1, true) ~= nil, true)
		local edited = Editor.scan("== west\n* <b>&\n~ temp x = {t}", doc)
		t.equal(edited.rows[2], doc.rows[2])
		t.equal(edited.rows[3] ~= doc.rows[3], true)
	end)
	t.test("editor: syntax roles become theme colors", function()
		local row = Editor.scan('= pier # color="knot"').rows[1]
		local text = Editor.color(row.rich, { knot = "112233" })
		t.equal(text, '<font color="#112233">= pier # color=&quot;knot&quot;</font>')
	end)
	t.test("theme: text is readable on the editor surfaces", function()
		local function luminance(hex: string): number
			local sum = 0
			for i, weight in { 0.2126, 0.7152, 0.0722 } do
				local v = (tonumber(string.sub(hex, i * 2 - 1, i * 2), 16) :: number) / 255
				sum += weight * (if v <= 0.04045 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4)
			end
			return sum
		end
		-- ScriptBackground, ScriptEditorCurrentLine and MainBackground in Studio 0.751.
		local surfaces = {
			{ Palette.dark, { "202227", "353741", "191A1F" } },
			{ Palette.light, { "FFFFFF", "EEEFF1" } },
		}
		for _, entry in surfaces do
			local palette: any, backgrounds: any = entry[1], entry[2]
			local colors = table.clone(palette.syntax)
			for _, name in { "muted", "dim", "success", "warning", "error" } do
				colors[name] = palette[name]
			end
			for name, color in colors do
				for _, background in backgrounds do
					local a, b = luminance(color), luminance(background)
					local ratio = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
					if ratio < 4.5 then
						error(`{name} {color} on {background}: {ratio}`)
					end
				end
			end
			local label, surface = luminance(palette.dangerText), luminance(palette.danger)
			t.equal((label + 0.05) / (surface + 0.05) >= 4.5, true)
		end
	end)
	t.test("theme: logo pixels use the given colors", function()
		local size = Logo.size
		local pixels = Logo.pixels({ 242, 242, 242 }, { 51, 51, 51 })
		t.equal(buffer.len(pixels), size * size * 4)
		local function at(x: number, y: number): string
			local offset = (y * size + x) * 4
			local parts = {}
			for i = 0, 3 do
				table.insert(parts, buffer.readu8(pixels, offset + i))
			end
			return table.concat(parts, ",")
		end
		t.equal(at(0, 0), "242,242,242,0")
		t.equal(at(32, 20), "242,242,242,255")
		t.equal(at(54, 18), "51,51,51,255")
	end)
	t.test("editor: block comment edits propagate", function()
		local doc = Editor.scan("/* note\nVAR hidden = 1\n*/\n= pier")
		t.equal(doc.rows[2].symbol, nil)
		local edited = Editor.scan("/* note */\nVAR hidden = 1\n*/\n= pier", doc)
		t.equal(assert(edited.rows[2].symbol, "missing variable").name, "hidden")
		t.equal(edited.rows[4], doc.rows[4])
	end)
	t.test("editor: cross-file completion uses byte offsets", function()
		local line = "岸 -> piX"
		local doc = Editor.scan(line)
		local symbols = Editor.symbols({
			a = doc,
			b = Editor.scan("== pier\nVAR pink = 1\n== function price()"),
		})
		local completion = assert(Editor.complete(doc, #line, symbols), "missing completion")
		local text, cursor = Editor.apply(line, completion, completion.items[1])
		t.equal(text, "岸 -> pier")
		t.equal(cursor, #text + 1)
		t.equal(Editor.complete(Editor.scan("// -> pi"), 9, symbols), nil)
		t.equal(Editor.complete(Editor.scan("plain"), 6, symbols), nil)
	end)
	t.test("editor: complete functions and includes", function()
		local symbols = Editor.symbols({ ["end.ink"] = Editor.scan("== function fare()") })
		for _, pair in { { "{fa", "{fare()" }, { "INCLUDE en", "INCLUDE end.ink" } } do
			local options = assert(
				Editor.complete(Editor.scan(pair[1]), #pair[1] + 1, symbols),
				"missing completion"
			)
			local text = Editor.apply(pair[1], options, options.items[1])
			t.equal(text, pair[2])
		end
	end)
	t.test("editor: replace the extension when completing inside a filename", function()
		local symbols = Editor.symbols({ ["route.ink"] = Editor.scan("") })
		local line = "INCLUDE ro.ink // route"
		local options = assert(Editor.complete(Editor.scan(line), 11, symbols), "missing file")
		local text = Editor.apply(line, options, options.items[1])
		t.equal(text, "INCLUDE route.ink // route")
	end)
	t.test("authoring: includes, entry selection and diagnostics", function()
		local files, main = Project.fromFiles({
			{ name = "a.ink", text = "-> nowhere" },
			{ name = "main.ink", text = "\239\187\191INCLUDE scenes/a.ink\r\n" },
		})
		t.equal(main, "main.ink")
		t.equal(files[main], "INCLUDE scenes/a.ink\n")
		local result = Project.compile(ink, files, main)
		t.equal(result.json, nil)
		t.equal(result.diagnostics[1].file, "a.ink")
		t.equal(result.diagnostics[1].line, 1)
		files["a.ink"] = "Hello"
		local valid = Project.compile(ink, files, main)
		t.equal(ink.Story.new(valid.json):Continue(), "Hello\n")
	end)
	t.test("authoring: add, rename and remove files", function()
		local files: Project.Files = { ["main.ink"] = "INCLUDE a.ink\nHello" }
		files["a.ink"] = "INCLUDE scenes/b.ink // b.ink\n"
		files["b.ink"] = "VAR b = 1"
		local added = Project.add(files, "main.ink", "c.ink")
		t.equal(added["main.ink"], "INCLUDE a.ink\nINCLUDE c.ink\nHello")
		t.equal(added["c.ink"], "")
		t.equal(files["c.ink"], nil)
		t.equal(Project.add({ m = "Hi" }, "m", "n.ink").m, "INCLUDE n.ink\nHi")
		local renamed = Project.rename(added, "b.ink", "d.ink")
		t.equal(renamed["a.ink"], "INCLUDE scenes/d.ink // b.ink\n")
		t.equal(renamed["d.ink"], "VAR b = 1")
		t.equal(renamed["b.ink"], nil)
		t.equal(#Project.compile(ink, renamed, "main.ink").diagnostics, 0)
		local removed = Project.remove(renamed, "a.ink")
		t.equal(removed["main.ink"], "INCLUDE c.ink\nHello")
		t.equal(removed["a.ink"], nil)
		t.equal(#Project.compile(ink, removed, "main.ink").diagnostics, 0)
	end)
	t.test("authoring: names of files", function()
		local files = { ["a.ink"] = "", ["b.ink"] = "" }
		t.equal(Project.filename(files, " pier "), "pier.ink")
		t.equal(Project.filename(files, "Pier.INK"), "Pier.INK")
		t.equal(Project.filename(files, "a", "a.ink"), "a.ink")
		for _, name in { "", "  ", ".ink", "a", "x/y", "x\\y", "it's", 'a"b', "a\nb" } do
			t.equal(pcall(Project.filename, files, name, nil), false)
		end
	end)
	t.test("editor: line and column of the cursor", function()
		local doc = Editor.scan("-> a\n渡 ferry\n")
		local function at(cursor: number): string
			local row, offset = Editor.position(doc, cursor)
			return `{row}:{Editor.column(doc.rows[row], offset)}`
		end
		t.equal(at(1), "1:1")
		t.equal(at(5), "1:5")
		t.equal(at(6), "2:1")
		t.equal(at(9), "2:2")
		t.equal(at(15), "2:8")
		t.equal(at(16), "3:1")
	end)
	t.test("languages: the same texts and values in each", function()
		local problems = {}
		for name, texts: { [string]: string } in Language.all do
			for key, english: string in Language.all.en do
				for value in string.gmatch(english, "{%w+}") do
					if not string.find(texts[key] or "", value, 1, true) then
						table.insert(problems, `{name}: {key} without {value}`)
					end
				end
				if (texts[key] or "") == "" then
					table.insert(problems, `{name}: no {key}`)
				end
			end
			for key in texts do
				if not Language.all.en[key] then
					table.insert(problems, `{name}: unknown {key}`)
				end
			end
		end
		t.equal(table.concat(problems, ", "), "")
	end)
	t.test("languages: from the locale of Studio", function()
		local expected: { [string]: string } = {
			en_US = "en",
			de_DE = "de",
			["pt-PT"] = "pt-br",
			pt_BR = "pt-br",
			zh_TW = "zh-tw",
			zh_HK = "zh-tw",
			["zh-Hant-TW"] = "zh-tw",
			zh_CN = "zh-cn",
			["zh-cjv"] = "zh-cn",
			ja = "ja",
			sv_SE = "en",
			[""] = "en",
		}
		for locale, name in expected do
			t.equal(`{locale} {Language.find(locale)}`, `{locale} {name}`)
		end
		Language.use("zh_TW")
		local message = Language.text("saved", { name = "100%1" })
		local kind, term = Language.term("Variable"), Language.term("Knot")
		Language.use("en_US")
		t.equal(message, "已儲存：100%1")
		t.equal(kind, "變數")
		t.equal(term, "Knot")
		t.equal(Language.text("position", { line = 3, column = 7 }), "Ln 3, Col 7")
	end)
	t.test("authoring: reject duplicate and binary files", function()
		t.throws("Duplicate", function()
			Project.fromFiles({ { name = "a.ink", text = "" }, { name = "a.ink", text = "" } })
		end)
		t.throws("UTF-8", function()
			Project.fromFiles({ { name = "a.ink", text = "\255" } })
		end)
	end)
	t.test("authoring: chunking respects UTF-8 boundaries", function()
		local text = string.rep("a", 179999) .. string.rep("海", 62000)
		local chunks = Project.chunks(text)
		t.equal(#chunks, 3)
		t.equal(table.concat(chunks), text)
		for _, chunk in chunks do
			t.equal(utf8.len(chunk) ~= nil, true)
		end
		t.equal(Project.chunks("")[1], "")
	end)
	t.test("preview: inspect, replay and stop at changed choices", function()
		local session = play(Project.example)
		t.equal(session.lines[1].tags[1], "dusk")
		t.equal(#session.story.currentChoices, 2)
		Preview.choose(session, 1)
		while session.busy do
			Preview.tick(session)
		end
		t.equal(session.failure, nil)
		t.equal(Preview.inspect(session)[5][2], "1")
		local updated =
			play((string.gsub(Project.example, "tickets = 2", "tickets = 4")), session.path)
		t.equal(updated.story.variablesState.tickets, 3)
		local changed = play((string.gsub(Project.example, "Show a ticket", "Stay")), session.path)
		t.equal(#changed.path, 0)
		t.equal(#changed.story.currentChoices, 2)
	end)
	t.test("preview: never bind game functions", function()
		local session = play("EXTERNAL radio()\n~ radio()")
		t.equal(session.failure ~= nil, true)
	end)
	t.test("preview: an ink fallback can stand in for an external", function()
		local session = play("EXTERNAL radio()\n{radio()}\n-> END\n== function radio()\n~ return 7")
		t.equal(session.failure, nil)
		t.equal(session.lines[1].text, "7")
	end)
	t.test("preview: pause endless output", function()
		local session = play("-> loop\n== loop\nmore\n-> loop")
		t.equal(session.failure ~= nil, true)
		t.equal(session.busy, false)
	end)
end
