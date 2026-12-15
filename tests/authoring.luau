--!strict

local harness = require("./harness")
local Editor = require("../plugin/core/Editor")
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
