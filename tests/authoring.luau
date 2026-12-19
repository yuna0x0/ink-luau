--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local harness = require("./harness")
local Dependencies = require("../plugin/core/Dependencies")
local Navigation = require("../plugin/core/Navigation")
local Search = require("../plugin/core/Search")
local SearchField = require("../plugin/core/SearchField")
local Caret = require("../plugin/core/Caret")
local Editing = require("../plugin/core/Editing")
local Encoding = require("../plugin/core/Encoding")
local CliEncoding = require("../modules/cli/src/encoding")
local Editor = require("../plugin/core/Editor")
local IconData = require("../plugin/core/IconData")
local Language = require("../plugin/core/Language")
local Logo = require("../plugin/core/Logo")
local Palette = require("../plugin/core/Palette")
local Tabs = require("../plugin/core/Tabs")
local Project = require("../plugin/core/Project")
local Preview = require("../plugin/core/Preview")

return function(ink: any, t: harness.Harness)
	t.test("only direct imports of the shared Interaction module block older releases", function()
		local prefix = "local InkRoblox = game.ReplicatedStorage.InkRoblox\n"
		local import = "local play = require(InkRoblox.Interaction)"
		t.equal(Dependencies.usesInteraction(prefix .. import), true)
		t.equal(
			Dependencies.usesInteraction(
				[[require(game:GetService('ReplicatedStorage').InkRoblox:WaitForChild("Interaction"))]]
			),
			true
		)
		t.equal(
			Dependencies.usesInteraction("--[=[\n" .. import .. "\n]=]\n" .. prefix .. import),
			true
		)
		for _, source in
			{
				import,
				"local InkRoblox = game.ServerStorage.InkRoblox\n" .. import,
				prefix .. "local InkRoblox = script.Parent\n" .. import,
				prefix .. "local require = script.Parent\n" .. import,
				prefix .. "local s = [[\n" .. import .. "\n]]",
				prefix .. "-- " .. import,
				prefix .. "--[=[\n" .. import .. "\n]=]",
				prefix .. "if enabled then\n" .. import .. "\nend",
				prefix .. "local play = require(InkRoblox.Interaction2)",
				prefix .. "local play = require(InkRoblox.Stories)",
				prefix .. "local play = require(InkRoblox:FindFirstChild('Interaction'))",
			}
		do
			t.equal(Dependencies.usesInteraction(source), false)
		end
	end)

	local function play(source: string, replay: { Preview.Step }?): Preview.Session
		local result = Project.compile(ink, { ["main.ink"] = source }, "main.ink")
		local session = Preview.start(result.story, replay)
		while session.busy do
			Preview.tick(session)
		end
		return session
	end

	t.test("place setup: both choices play in each language", function()
		for locale in Language.all do
			Language.use(locale)
			local source = Language.text("helloStory")
			Language.use("en")
			local output = Project.compile(ink, { ["main.ink"] = source }, "main.ink")
			assert(output.json, locale)
			for choice = 1, 2 do
				local story = ink.Story.new(output.json)
				assert(story:ContinueMaximally() ~= "" and #story.currentChoices == 2, locale)
				local original = story.variablesState.reply
				assert(type(original) == "string" and original ~= "", locale)
				story.variablesState.reply = "Updated 貓"
				story:ChooseChoiceIndex(choice)
				local text = story:ContinueMaximally()
				assert(text ~= "" and not story.canContinue, locale)
				assert((text == "Updated 貓\n") == (choice == 1), locale)
				story:ResetState()
				t.equal(story.variablesState.reply, original)
			end
		end
	end)

	t.test("editing: backward UTF-8 selection, replacement and undo", function()
		local h = Editing.new("a貓😺\nb")
		Editing.selectRange(h, 2, #"a貓😺" + 1)
		t.equal(Editing.selected(h.now), "貓😺")
		Editing.record(h, Editing.replace(h.now, "猫"))
		t.equal(h.now.text, "a猫\nb")
		t.equal(h.now.cursor, 5)
		Editing.undo(h, false)
		t.equal(h.now.cursor, 2)
		t.equal(Editing.selected(h.now), "貓😺")
		Editing.undo(h, true)
		t.equal(h.now.text, "a猫\nb")
	end)
	t.test("editing: typing groups split at commands and redo clears after edits", function()
		local h = Editing.new("")
		Editing.record(h, Editing.replace(h.now, "a"), 0)
		Editing.record(h, Editing.replace(h.now, "b"), 0.3)
		Editing.record(h, Editing.replace(h.now, "c"), 2)
		Editing.undo(h, false)
		t.equal(h.now.text, "ab")
		Editing.undo(h, false)
		t.equal(h.now.text, "")
		Editing.record(h, Editing.replace(h.now, "new"))
		Editing.undo(h, true)
		t.equal(h.now.text, "new")
		t.equal(Editing.new("").now.text, "")
	end)
	t.test("search: find and replace are literal and wrap both ways", function()
		local h = Editing.new("a.*b.*")
		local hits = Search.matches(h.now.text, ".*", true, false)
		t.equal(Search.index(hits, 2, h.now, 0), 1)
		Editing.selectRange(h, 2, 4)
		t.equal(Search.index(hits, 2, h.now, -1), 2)
		Editing.selectRange(h, 7, 5)
		t.equal(Search.index(hits, 2, h.now, 1), 1)
		t.equal(Search.index({}, 2, h.now, 1), nil)
		t.equal(Search.replaceAll(h.now, hits, 2, "%1").text, "a%1b%1")
		t.equal(Search.replaceAll(h.now, {}, 0, "?").text, h.now.text)
	end)
	t.test("search: whole words, case and UTF-8 positions", function()
		local text = "Cat cat! cat_0 2cat 水cat cat."
		t.equal(#Search.matches(text, "cat", false, false), 6)
		t.equal(#Search.matches(text, "cat", true, true), 2)
		t.equal(#Search.matches(text, "cat", false, true), 3)
		t.equal(#Search.matches(text, "", false, true), 0)
		t.equal(Search.matches(text, "水", true, false)[1], #"Cat cat! cat_0 2cat " + 1)
	end)
	t.test("search: replace all uses the same options and undoes once", function()
		local h = Editing.new("A=a a_ a")
		local hits = Search.matches(h.now.text, "a", false, true)
		Editing.record(h, Search.replaceAll(h.now, hits, 1, "cat"))
		t.equal(h.now.text, "cat=cat a_ cat")
		Editing.undo(h, false)
		t.equal(h.now.text, "A=a a_ a")
	end)
	t.test("search: a query and a replacement can contain line breaks", function()
		local h = Editing.new("a\nb\na\nb\n")
		local hits = Search.matches(h.now.text, "a\nb", true, false)
		t.equal(#hits, 2)
		t.equal(hits[2], 5)
		t.equal(Search.index(hits, 3, h.now, 0), 1)
		Editing.record(h, Search.replaceAll(h.now, hits, 3, "x\n\ny"))
		t.equal(h.now.text, "x\n\ny\nx\n\ny\n")
		Editing.undo(h, false)
		t.equal(h.now.text, "a\nb\na\nb\n")
		t.equal(#Search.matches(h.now.text, "\n", true, false), 4)
	end)
	t.test("editing: every line ending becomes one line feed", function()
		t.equal(Editing.breaks("a\r\nb\rc\nd"), "a\nb\nc\nd")
		t.equal(Editing.breaks("\r\r\n\n\r"), "\n\n\n\n")
		t.equal(Editing.breaks("水\r\n"), "水\n")
		local plain = "a\nb"
		t.equal(Editing.breaks(plain), plain)
		-- Positions are one-based, as the native cursor reports them.
		local raw = "a\r\nb\r\nc\rd"
		t.equal(Editing.shift(raw, 1), 1)
		t.equal(Editing.shift(raw, 3), 3)
		t.equal(Editing.shift(raw, 4), 3)
		t.equal(Editing.shift(raw, 7), 5)
		t.equal(Editing.shift(raw, #raw + 1), #Editing.breaks(raw) + 1)
		t.equal(Editing.shift(raw, -1), -1)
		local s = Editing.replace(Editing.new("one two").now, Editing.breaks("1\r\n"))
		t.equal(s.text, "1\none two")
		t.equal(s.cursor, 3)
	end)
	t.test("editing: tell a typed line break from other changes", function()
		-- At the end, at the start, inside, and next to a break that was there
		t.equal(Editing.typedBreak("ferry\n", "ferry"), 6)
		t.equal(Editing.typedBreak("\nferry", "ferry"), 1)
		t.equal(Editing.typedBreak("fe\nrry", "ferry"), 3)
		t.equal(Editing.typedBreak("\n", ""), 1)
		t.equal(Editing.typedBreak("a\n\nb", "a\nb"), 3)
		-- Over a selection without a line break
		t.equal(Editing.typedBreak("\n", "ferry"), 1)
		t.equal(Editing.typedBreak("f\ny", "ferry"), 2)
		t.equal(Editing.typedBreak("水\n", "水路"), 4)
		-- Other changes
		t.equal(Editing.typedBreak("ferry", "ferry"), nil)
		t.equal(Editing.typedBreak("ferrys", "ferry"), nil)
		t.equal(Editing.typedBreak("ferr", "ferry"), nil)
		t.equal(Editing.typedBreak("", "\n"), nil)
		t.equal(Editing.typedBreak("a\n\n\nb", "a\nb"), nil)
		t.equal(Editing.typedBreak("ab\ncd", "abX\ncd"), nil)
		t.equal(Editing.typedBreak("a\n", "ab\n"), nil)
		t.equal(Editing.typedBreak("a\nb", "a\n\nb"), nil)
		t.equal(Editing.typedBreak("a\nd", "ab\ncd"), nil)
		t.equal(Editing.typedBreak("ferry\nx", "ferry"), nil)
	end)
	t.test("search: seed at the current ink word or a selection across rows", function()
		local h = Editing.new("boat. boat_水\nline two")
		for _, pos in { 7, 9, 12, 15 } do
			Editing.selectRange(h, pos, -1)
			local text, at = Search.seed(h.now)
			t.equal(text, "boat_水")
			t.equal(at, 7)
		end
		Editing.selectRange(h, 6, -1)
		t.equal(Search.seed(h.now), "")
		Editing.selectRange(h, 7, 20)
		t.equal(Search.seed(h.now), "boat_水\nline")
		Editing.selectRange(h, #h.now.text + 1, -1)
		t.equal(Search.seed(h.now), "two")
	end)
	t.test(
		"search: scope excludes partial hits and respects surrounding word boundaries",
		function()
			local slice = { first = 2, limit = 11 }
			local hits = Search.matches("xcat cat cat", "cat", false, false, nil, slice)
			t.equal(#hits, 2)
			t.equal(hits[1], 2)
			hits = Search.matches("xcat cat cat", "cat", false, true, nil, slice)
			t.equal(#hits, 1)
			t.equal(hits[1], 6)
			t.equal(Search.matches("aaa", "aa", false, false, nil, { first = 2, limit = 4 })[1], 2)
		end
	)
	t.test("search: scoped Replace All, deletion and undo keep the outside text", function()
		local h = Editing.new("a a a a")
		local scope = { first = 3, limit = 6 }
		local original = h.now.text
		for _, replacement in { "水\na", "" } do
			local hits = Search.matches(original, "a", true, false, nil, scope)
			Editing.record(h, Search.replaceAll(h.now, hits, 1, replacement))
			local result = h.now.text
			t.equal(result, "a " .. replacement .. " " .. replacement .. " a")
			t.equal(Search.resize(scope, original, result), true)
			t.equal(scope.limit, #result - 1)
			Editing.undo(h, false)
			t.equal(h.now.text, original)
			t.equal(Search.resize(scope, result, original), true)
			t.equal(scope.limit, 6)
		end
		t.equal(Search.resize(scope, original, "b a a a"), false)
		t.equal(Search.resize(scope, original, "a a a b"), false)
		t.equal(Search.resize(scope, original, "a"), false)
		t.equal(Search.resize(scope, original, "a  a"), true)
		t.equal(#Search.matches("a  a", "a", true, false, nil, scope), 0)
	end)
	t.test("search: recent entries are distinct, bounded and retain line breaks", function()
		local field = SearchField.new()
		local entries = field.recent
		for i = 1, 30 do
			SearchField.set(field, tostring(i))
			SearchField.remember(field)
		end
		for _, text in { "x\ny", "20", "", string.rep("x", 4097) } do
			SearchField.set(field, text)
			SearchField.remember(field)
		end
		t.equal(#entries, 20)
		t.equal(entries[1], "20")
		t.equal(entries[2], "x\ny")
		t.equal(entries[20], "12")
	end)
	t.test("search: single-line previews preserve literal escapes and blank lines", function()
		t.equal(SearchField.preview("水\n\nline\t<&>"), "水 \\n  \\n line \\t <&>")
		t.equal(SearchField.preview("\\n"), "\\\\n")
		t.equal(SearchField.preview("\r\n"), " \\r  \\n ")
	end)
	t.test("search: all 20 menu positions recall the original multiline text", function()
		local field = SearchField.new()
		for i = 20, 1, -1 do
			SearchField.set(field, "船\n" .. i)
			SearchField.remember(field)
		end
		for i = 1, 20 do
			t.equal(SearchField.preview(field.recent[i]), "船 \\n " .. i)
			t.equal(SearchField.recall(field, i), true)
			t.equal(field.value.text, "船\n" .. i)
		end
	end)
	local function recalledField()
		local field = SearchField.new()
		for _, text in { "old", "水\nline" } do
			SearchField.set(field, text)
			SearchField.remember(field)
		end
		SearchField.set(field, "a\nb\nc")
		return field
	end
	t.test("search: only the first and last lines can cross into history", function()
		for i = 1, 6 do
			local field = recalledField()
			field.value.cursor = i
			t.equal(SearchField.navigate(field, true), i <= 2)
			t.equal(field.position, if i <= 2 then 1 else 0)
		end
		for _, i in { 1, 4, 5, 7, 9 } do
			local field = recalledField()
			t.equal(SearchField.recall(field, 1), true)
			field.value.cursor = i
			t.equal(SearchField.navigate(field, false), i >= 5)
			t.equal(field.position, if i >= 5 then 0 else 1)
		end
	end)
	t.test("search: empty edge lines and UTF-8 drafts keep their caret", function()
		local field = recalledField()
		SearchField.set(field, "\n水\n")
		field.value.cursor, field.value.anchor = 1, 1
		t.equal(SearchField.navigate(field, true), true)
		t.equal(field.value.text, "水\nline")
		t.equal(SearchField.navigate(field, true), false)
		field.value.cursor = 1
		t.equal(SearchField.navigate(field, true), true)
		t.equal(field.value.text, "old")
		t.equal(SearchField.navigate(field, true), false)
		t.equal(SearchField.navigate(field, false), true)
		t.equal(SearchField.navigate(field, false), true)
		t.equal(field.value.text, "\n水\n")
		t.equal(field.value.cursor, 1)
		t.equal(field.value.anchor, 1)
		t.equal(SearchField.navigate(field, false), false)
	end)
	t.test("search: skip a duplicate latest entry and leave recall on edit", function()
		local field = recalledField()
		SearchField.set(field, "水\nline")
		field.value.cursor = 1
		t.equal(SearchField.navigate(field, true), true)
		t.equal(field.value.text, "old")
		t.equal(SearchField.navigate(field, false), true)
		t.equal(field.position, 0)
		t.equal(field.value.cursor, 1)
		SearchField.recall(field, 2)
		SearchField.change(field, "new", 4, 0)
		t.equal(SearchField.navigate(field, false), false)
		t.equal(field.value.text, "new")
		t.equal(field.draft, nil)
		SearchField.recall(field, 1)
		SearchField.insertBreak(field)
		t.equal(field.position, 0)
		t.equal(field.draft, nil)
	end)
	t.test("search: clearing each list removes its draft and survives closing", function()
		local find, replace = recalledField(), recalledField()
		for _, field in { find, replace } do
			SearchField.recall(field, 1)
			SearchField.clearHistory(field)
			SearchField.remember(field, true)
			t.equal(#field.recent, 0)
			t.equal(field.draft, nil)
			t.equal(SearchField.recall(field, 1), false)
			t.equal(SearchField.navigate(field, false), false)
			t.equal(field.value.text, "水\nline")
			if field == find then
				t.equal(#replace.recent, 2)
				t.equal(replace.value.text, "a\nb\nc")
			end
		end
		SearchField.remember(find)
		t.equal(#find.recent, 1)
		t.equal(#replace.recent, 0)
	end)
	t.test("search: horizontal moves, Home, End and selection cannot recall", function()
		local field = recalledField()
		SearchField.set(field, "x")
		local native, offset = SearchField.input("x", true)
		for _, pos in { 1, 3, #native - 1, #native + 1 } do
			t.equal(SearchField.move(field, offset, pos, -1), false)
		end
		t.equal(SearchField.move(field, offset, 2, offset + 2), false)
		t.equal(field.value.cursor, 1)
		t.equal(field.value.anchor, 2)
		t.equal(SearchField.move(field, offset, #native + 1, 1), false)
		t.equal(Editing.selected(field.value), "x")
		t.equal(SearchField.move(field, offset, 2, -1), true)
		local recalled = SearchField.input(field.value.text, true)
		t.equal(SearchField.move(field, offset, #recalled, -1), true)
		t.equal(field.value.text, "x")
	end)
	t.test("search: dragging from blank space selects only the visible text", function()
		for _, text in { "ticket", "船\n水", "a\n\n", "" } do
			local field = recalledField()
			SearchField.set(field, text)
			local native, offset = SearchField.input(text, true)
			local edge = #native - 1
			for _, pos in { edge, offset + 1 } do
				local recalled, adjust = SearchField.move(field, offset, pos, edge, true)
				t.equal(recalled, false)
				t.equal(adjust, true)
				t.equal(field.value.anchor, #text + 1)
			end
			t.equal(Editing.selected(field.value), text)
			SearchField.move(field, offset, edge, offset + 1, true)
			t.equal(Editing.selected(field.value), text)
		end
	end)
	t.test("search: vertical padding maps to the first or last visible line", function()
		local function nearest(line: string, x: number): number
			return if x < 10 then 0 else #line
		end
		local text = "a👩🏽‍💻b\n\n船票"
		t.equal(SearchField.point(text, 0, 30, nearest), #"a👩🏽‍💻b" + 1)
		t.equal(SearchField.point(text, 1, 48, nearest), #"a👩🏽‍💻b\n" + 1)
		t.equal(SearchField.point(text, 2, 90, nearest), #text + 1)
		t.equal(SearchField.point(text, 3, 0, nearest), #text - #"船票" + 1)
		t.equal(SearchField.point("", 0, 7, nearest), 1)
	end)
	t.test("search: mouse presses on history rows never recall a query or draft", function()
		local field = recalledField()
		SearchField.set(field, "ticket")
		local _, offset = SearchField.input("ticket", true)
		t.equal(SearchField.move(field, offset, 2, -1, true), false)
		t.equal(field.value.cursor, 1)
		t.equal(SearchField.move(field, offset, 2, -1), true)
		local native = SearchField.input(field.value.text, true)
		t.equal(SearchField.move(field, offset, #native, -1, true), false)
		t.equal(field.position, 1)
		t.equal(field.value.cursor, #field.value.text + 1)
		t.equal(SearchField.move(field, offset, #native, -1), true)
		t.equal(field.value.text, "ticket")
	end)
	t.test("search: native rows stay outside text, deletion and paste", function()
		for _, text in { "", "one", "\n", "\n\n", "船\n水", "a\u{200b}b" } do
			local native, offset = SearchField.input(text, true)
			local result, cursor = SearchField.read("", native, offset + #text + 1)
			t.equal(result, text)
			t.equal(cursor, #text + 1)
			t.equal(SearchField.input(text, false), text)
			t.equal(SearchField.read(text, "\n\n" .. string.sub(native, offset + 1), 3), text)
			t.equal(
				SearchField.read(
					text,
					string.sub(native, 1, offset + #text) .. "\n\n",
					offset + #text + 1
				),
				text
			)
			t.equal(SearchField.read(text, "paste\r\n船", 11), "paste\r\n船")
		end
	end)
	t.test(
		"search: Enter navigates or replaces even with a native break in either order",
		function()
			for _, replacement in { false, true } do
				local action = if replacement then "replace" else "next"
				for _, ending in { "\r", "\n", "\r\n" } do
					for _, before in { true, false } do
						local field = SearchField.new()
						SearchField.change(field, "a水\nb", 2, 0)
						field.value.anchor = 6
						if before then
							SearchField.change(field, "a" .. ending .. "b", 3, 0.98)
						end
						t.equal(SearchField.enter(field, replacement, false, false, 1), action)
						if not before then
							SearchField.change(field, "a" .. ending .. "b", 3, 1.02)
						end
						t.equal(field.value.text, "a水\nb")
						t.equal(field.value.cursor, 2)
						t.equal(field.value.anchor, 6)
						t.equal(SearchField.enter(field, replacement, false, false, 1.06), action)
						t.equal(field.value.text, "a水\nb")
					end
				end
			end
		end
	)
	t.test(
		"search: Ctrl+Enter in both fields and Shift+Enter in Replace insert one break",
		function()
			for _, replacement in { false, true } do
				for _, shift in { false, true } do
					for _, before in { true, false } do
						local field = SearchField.new()
						SearchField.change(field, "ab", 2, 0)
						if before then
							SearchField.change(field, "a\rb", 3, 0.99)
						end
						t.equal(SearchField.enter(field, replacement, shift, true, 1), "newline")
						if not before then
							SearchField.change(field, "a\n\rb", 4, 1.01)
						end
						t.equal(field.value.text, "a\nb")
						t.equal(field.value.cursor, 3)
						t.equal(SearchField.enter(field, true, true, false, 2), "newline")
						t.equal(field.value.text, "a\n\nb")
					end
				end
			end
		end
	)
	t.test("search: Shift+Enter preserves the query in either event order", function()
		for _, ending in { "\r", "\n", "\r\n" } do
			local field = SearchField.new()
			SearchField.change(field, "The", 1, 0)
			SearchField.change(field, ending .. "The", 2, 1)
			local pending = field.before
			assert(pending, "A typed break must wait for Enter")
			t.equal(pending.text, "The")
			-- A deferred Text signal observes the normalised value.
			SearchField.change(field, "\nThe", 2, 1.01)
			t.equal(field.before, pending)
			t.equal(SearchField.enter(field, false, true, false, 1.04), "previous")
			t.equal(field.value.text, "The")
			t.equal(field.value.cursor, 1)
			t.equal(SearchField.enter(field, false, true, false, 2), "previous")
			SearchField.change(field, ending .. "The", 2, 2.04)
			t.equal(field.value.text, "The")
			t.equal(field.value.cursor, 1)
			t.equal(SearchField.enter(field, false, false, false, 2.06), "next")
		end
	end)
	t.test("search: a break followed by typing cannot undo the typing", function()
		local field = SearchField.new()
		SearchField.change(field, "The", 4, 0)
		SearchField.change(field, "The\r", 5, 1)
		SearchField.change(field, "The\nx", 6, 1.03)
		t.equal(SearchField.enter(field, false, true, false, 1.07), "previous")
		t.equal(field.value.text, "The\nx")
		SearchField.change(field, "The\nxy", 7, 1.09)
		SearchField.change(field, "The\nxy\r", 8, 1.11)
		t.equal(field.value.text, "The\nxy\n")
		t.equal(SearchField.enter(field, false, false, false, 1.14), "next")
		t.equal(field.value.text, "The\nxy")
	end)
	t.test("search: the native caret moves before the text changes", function()
		local field = SearchField.new()
		SearchField.change(field, "The", 2, 0)
		SearchField.change(field, "\rThe", 2, 1)
		t.equal(SearchField.enter(field, false, true, false, 1.04), "previous")
		t.equal(field.value.cursor, 1)
		t.equal(field.value.anchor, 1)
		t.equal(SearchField.enter(field, false, true, false, 2), "previous")
		field.value.cursor, field.value.anchor = 2, 2
		SearchField.change(field, "\rThe", 2, 2.04)
		t.equal(field.value.cursor, 1)
		t.equal(field.value.text, "The")
	end)
	t.test("search: a modified Enter inserts just one break per press", function()
		local field = SearchField.new()
		SearchField.change(field, "水路", 4, 0)
		t.equal(SearchField.enter(field, false, false, true, 1), "newline")
		SearchField.change(field, "水\n路", 5, 1.01)
		t.equal(field.value.text, "水\n路")
		SearchField.change(field, "水\n\r路", 6, 1.04)
		t.equal(field.value.text, "水\n路")
		t.equal(field.value.cursor, 5)
		SearchField.change(field, "水\n\r路", 6, 1.08)
		t.equal(SearchField.enter(field, false, false, true, 1.12), "newline")
		t.equal(field.value.text, "水\n\n路")
		t.equal(SearchField.enter(field, false, false, true, 1.16), "newline")
		t.equal(field.value.text, "水\n\n\n路")
		t.equal(SearchField.enter(field, false, false, false, 1.20), "next")
	end)
	t.test("search: replace a selection or restore it on previous match", function()
		local field = SearchField.new()
		SearchField.change(field, "a\nb", 4, 0)
		field.value.anchor = 1
		SearchField.change(field, "\r", 2, 1)
		t.equal(SearchField.enter(field, false, true, false, 1.02), "previous")
		t.equal(field.value.text, "a\nb")
		t.equal(field.value.anchor, 1)
		t.equal(field.value.cursor, 4)
		t.equal(SearchField.enter(field, false, false, true, 2), "newline")
		t.equal(field.value.text, "\n")
		t.equal(field.value.cursor, 2)
	end)
	t.test("search: a break beside another break, a paste and a focus change", function()
		local field = SearchField.new()
		SearchField.change(field, "a\r\nb", 2, 0)
		SearchField.change(field, "a\r\nb", 3, 1)
		t.equal(field.value.text, "a\n\nb")
		t.equal(SearchField.enter(field, false, true, false, 1.02), "previous")
		t.equal(field.value.text, "a\nb")
		t.equal(SearchField.enter(field, false, true, false, 2), "previous")
		SearchField.finish(field)
		SearchField.change(field, "a\n\nb", 3, 2.04)
		t.equal(field.value.text, "a\n\nb")
		t.equal(SearchField.enter(field, false, false, false, 3), "next")
		SearchField.change(field, "a\r\nb\rc", 7, 4)
		t.equal(SearchField.enter(field, false, false, false, 4.02), "next")
		t.equal(field.value.text, "a\nb\nc")
	end)
	t.test("navigation: follow includes and qualified diverts across files", function()
		local docs = {
			main = Editor.scan("INCLUDE dir/side.ink\n-> pier.ramp\n-> pier\n// -> pier\nThe pier"),
			["side.ink"] = Editor.scan("=== pier ===\n= ramp\n-> END"),
		}
		local function at(line: number)
			return Navigation.resolve(docs, "main", docs.main.offsets[line] + 4)
		end
		t.equal(assert(at(1), "missing include").file, "side.ink")
		t.equal(assert(at(2), "missing stitch").line, 2)
		t.equal(assert(at(3), "missing knot").line, 1)
		t.equal(at(4), nil)
		t.equal(at(5), nil)
	end)
	t.test("navigation: the current knot wins for local stitches", function()
		local doc =
			Editor.scan("=== a\n= hello\n=== b\n-> hello\n= hello\n=== function go()\n~ return 1")
		local target = Navigation.resolve({ m = doc }, "m", doc.offsets[4] + 4)
		t.equal(assert(target, "missing local stitch").line, 5)
		local outline = Navigation.outline(doc)
		t.equal(#outline, 5)
		t.equal(outline[5].kind, "Function")
		t.equal(outline[4].line, 5)
	end)
	t.test("navigation: comments and ambiguous targets have no action", function()
		local doc = Editor.scan("/*\n=== ghost\n-> pier\n*/\n-> pier")
		local docs = { m = doc, a = Editor.scan("=== pier"), b = Editor.scan("=== pier") }
		t.equal(#Navigation.outline(doc), 0)
		t.equal(Navigation.resolve(docs, "m", doc.offsets[3] + 4), nil)
		t.equal(Navigation.resolve(docs, "m", doc.offsets[5] + 4), nil)
	end)

	t.test("editing: selected lines stop at column one, indent and comments round trip", function()
		local h = Editing.new("first\n  second\n\nthird")
		Editing.selectRange(h, 1, #"first\n  second\n\n" + 1)
		local marked = Editing.lines(h.now, "comment")
		t.equal(marked.text, "// first\n  // second\n\nthird")
		t.equal(Editing.lines(marked, "comment").text, h.now.text)
		t.equal(Editing.lines(Editing.lines(h.now, "indent"), "outdent").text, h.now.text)
	end)
	t.test("editing: duplicate the current line at boundaries and at EOF", function()
		local h = Editing.new("one\n貓")
		Editing.selectRange(h, 4, -1)
		t.equal(Editing.lines(h.now, "duplicateLines").text, "one\none\n貓")
		Editing.selectRange(h, #h.now.text + 1, -1)
		local copy = Editing.lines(h.now, "duplicateLines")
		t.equal(copy.text, "one\n貓\n貓")
		t.equal(copy.cursor, #copy.text + 1)
	end)
	t.test("editor: the cat mask has a clear background and a visible body", function()
		local mask, w, h = Logo.cat()
		t.equal(w, 360)
		t.equal(h, 324)
		t.equal(buffer.len(mask), w * h * 4)
		t.equal(buffer.readu8(mask, 3), 0)
		t.equal(buffer.readu8(mask, (w * 50 + w / 2) * 4 + 3), 255)
	end)
	t.test("editor: icons decode to complete masks with visible strokes", function()
		for key in IconData.icons do
			local pixels, strokes = 0, 0
			for count, alpha in string.gmatch(IconData.icons[key], "(%x%x)(%x%x)") do
				local length = tonumber(count, 16) :: number
				pixels += length
				if (tonumber(alpha, 16) :: number) >= 110 then
					strokes += length
				end
			end
			t.equal(pixels, IconData.size ^ 2)
			assert(strokes > 0 and strokes < pixels, key)
		end
	end)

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
	t.test("tabs: insert after active and preserve recency through reordering", function()
		local open, recent = {}, {}
		Tabs.visit(open, recent, "", "a")
		Tabs.visit(open, recent, "a", "c")
		Tabs.visit(open, recent, "c", "a")
		Tabs.visit(open, recent, "a", "b")
		t.equal(table.concat(open), "abc")
		Tabs.move(open, "b", 3)
		t.equal(table.concat(open), "acb")
		Tabs.forget(recent, "b")
		t.equal(recent[#recent], "a")
	end)
	t.test("tabs: use measured midpoints in either direction and accept end drops", function()
		local widths = { 100, 200, 140, 80 }
		local index, right = Tabs.drop(widths, 1, 370)
		t.equal(index, 3)
		t.equal(right, 440)
		local before, left = Tabs.drop(widths, 4, 200)
		t.equal(before, 2)
		t.equal(left, 100)
		t.equal(Tabs.drop(widths, 1, 560), 4)
		t.equal(Tabs.drop(widths, 2, 297), 2)
	end)
	t.test("editor: complete a Unicode filename with spaces before a comment", function()
		local line = "INCLUDE 南 口.ink // included"
		local symbols = Editor.symbols({ ["西 口.ink"] = Editor.scan("") })
		local options = assert(Editor.complete(Editor.scan(line), 9, symbols), "missing file")
		local text = Editor.apply(line, options, options.items[1])
		t.equal(text, "INCLUDE 西 口.ink // included")
	end)
	t.test("authoring: existing source names with apostrophes still import", function()
		local files, main = Project.fromFiles({ { name = "O'Brien.ink", text = "Hello" } })
		t.equal(files[main], "Hello")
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
	t.test("history: clean files follow the place and other local edits survive", function()
		local saved = { a = "old", b = "old", c = "old" }
		local working = { a = "draft", b = "old", c = "old", extra = "" }
		local restored = { a = "old", b = "restored", added = "new" }
		local result = assert(Project.reconcile(saved, working, restored))
		t.equal(
			Project.matches(result, { a = "draft", b = "restored", added = "new", extra = "" }),
			true
		)
		t.equal(working.b, "old")
		t.equal(working.c, "old")
		t.equal(restored.a, "old")
	end)
	t.test("history: conflicting edits, removals and additions require review", function()
		local saved, working = { a = "old" }, { a = "draft" }
		t.equal(Project.reconcile(saved, working, { a = "incoming" }), nil)
		t.equal(Project.reconcile(saved, working, {}), nil)
		t.equal(Project.reconcile(saved, {}, { a = "incoming" }), nil)
		t.equal(Project.reconcile({}, working, { a = "incoming" }), nil)
		t.equal(assert(Project.reconcile(saved, working, working)).a, "draft")
		t.equal(assert(Project.reconcile({}, working, working)).a, "draft")
	end)
	t.test("authoring: a file save compiles with the saved siblings", function()
		local saved = { ["main.ink"] = "INCLUDE route.ink\n-> END", ["route.ink"] = "old" }
		local files =
			{ ["main.ink"] = "-> missing", ["route.ink"] = "new", ["extra.ink"] = "added" }
		local names = { ["main.ink"] = "main.ink", ["route.ink"] = "route.ink" }
		local copy = assert(Project.fileSnapshot(saved, files, names, "route.ink"))
		t.equal(copy["main.ink"], saved["main.ink"])
		t.equal(copy["extra.ink"], nil)
		t.equal(saved["route.ink"], "old")
		t.equal(ink.Story.new(Project.compile(ink, copy, "main.ink").json):Continue(), "new\n")
		t.equal(Project.matches(copy, files), false)
		t.equal(Project.matches(files, copy), false)
		t.equal(Project.matches(copy, table.clone(copy)), true)
		local added = assert(Project.fileSnapshot(copy, files, names, "extra.ink"))
		t.equal(added["extra.ink"], "added")
		t.equal(added["main.ink"], saved["main.ink"])
	end)
	t.test("authoring: a file save cannot commit a rename or reuse a deleted name", function()
		local saved = { ["a.ink"] = "A" }
		local files = { ["b.ink"] = "A", ["a.ink"] = "B" }
		local names = { ["a.ink"] = "b.ink" }
		t.equal(Project.fileSnapshot(saved, files, names, "a.ink"), nil)
		t.equal(Project.fileSnapshot(saved, files, names, "b.ink"), nil)
		t.equal(Project.fileSnapshot(saved, files, names, "c.ink"), nil)
		t.equal(Project.fileSnapshot(saved, files, { ["a.ink"] = "" }, "a.ink"), nil)
	end)
	t.test("discard keeps open tabs in order across renames and removes new files", function()
		local open = { "a", "new", "c", "b", "old" }
		Tabs.restore(open, { a = "b", b = "a", old = "c" }, { a = "", b = "", c = "" })
		t.equal(table.concat(open, ","), "b,c,a")
	end)
	t.test("discard restores only the selected file from the latest save", function()
		local saved: Project.Snapshot =
			{ files = { a = "saved", b = "" }, main = "a", name = "Story" }
		local working = { a = "other edit", b = "text" }
		local names = { a = "a", b = "b" }
		local copy, main = Project.discardFile(saved, working, names, "b", "b")
		assert(copy, "Expected a safe discard")
		t.equal(main, "b")
		t.equal(copy.a, "other edit")
		t.equal(copy.b, "")
		t.equal(working.b, "text")
		t.equal(saved.files.a, "saved")
		t.equal(Project.discardTarget(saved, copy, names, main, "b"), nil)
		t.equal(Project.discardTarget(saved, copy, names, main, "missing"), nil)
	end)
	t.test("discarding a rename restores the name, text and INCLUDE paths", function()
		local saved: Project.Snapshot = { files = { a = "old", b = "INCLUDE a" }, main = "b" }
		local working = { renamed = "edit", b = "INCLUDE folder/renamed // keep\nother edit" }
		local copy, main =
			Project.discardFile(saved, working, { a = "renamed", b = "b" }, "renamed", "renamed")
		assert(copy, "Expected a safe discard")
		t.equal(main, "a")
		t.equal(copy.renamed, nil)
		t.equal(copy.a, "old")
		t.equal(copy.b, "INCLUDE folder/a // keep\nother edit")
		t.equal(working.renamed, "edit")
	end)
	t.test("discarding a new file removes references and keeps a renamed main", function()
		local saved: Project.Snapshot = { files = { a = "old" }, main = "a" }
		local working = Project.add({ b = "keep" }, "b", "new")
		local copy, main = Project.discardFile(saved, working, { a = "b" }, "new", "new")
		assert(copy, "Expected a safe discard")
		t.equal(main, "b")
		t.equal(copy.b, "keep")
		t.equal(copy.new, nil)
		t.equal(working.new, "")
	end)
	t.test("discard cannot overwrite a reused name or remove the only main", function()
		local saved: Project.Snapshot = { files = { a = "old" }, main = "a" }
		local working = { b = "edited", a = "unrelated" }
		local names = { a = "b" }
		t.equal(Project.discardFile(saved, working, names, "a", "a"), nil)
		t.equal(Project.discardFile(saved, working, names, "a", "b"), nil)
		t.equal(Project.discardFile(saved, { b = "only" }, { a = "" }, "b", "b"), nil)
		local restored = assert(Project.discardFile(saved, working, { a = "" }, "b", "a"))
		t.equal(restored.a, "old")
		t.equal(restored.b, "edited")
	end)
	t.test("authoring: preview checks the chosen main file and its nested includes", function()
		local files = {
			["start.ink"] = "INCLUDE scenes/first.ink\n-> END",
			["first.ink"] = "INCLUDE 海.ink",
			["海.ink"] = "Hello",
		}
		local message, role = Project.inspect(ink, files, "start.ink")
		t.equal(role, "success")
		t.equal(message, Language.text("ready"))
		local outside, changed = Project.inspect(ink, files, "海.ink")
		t.equal(changed, "warning")
		t.equal(outside, Language.text("notIncluded", { count = 2 }))
		t.equal(files["start.ink"], "INCLUDE scenes/first.ink\n-> END")
	end)
	t.test("authoring: preview reports missing includes and source errors", function()
		local files = { ["main.ink"] = "INCLUDE lost.ink" }
		local missing, role = Project.inspect(ink, files, "main.ink")
		t.equal(role, "error")
		t.equal(string.find(missing, "lost.ink", 1, true) ~= nil, true)
		files["lost.ink"] = "-> nowhere"
		local broken, severity = Project.inspect(ink, files, "main.ink")
		t.equal(severity, "error")
		t.equal(string.find(broken, "lost.ink:1", 1, true), 1)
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
		local removed, entry = Project.remove(renamed, "a.ink", "main.ink")
		t.equal(entry, "main.ink")
		t.equal(removed["main.ink"], "INCLUDE c.ink\nHello")
		t.equal(removed["a.ink"], nil)
		t.equal(#Project.compile(ink, removed, "main.ink").diagnostics, 0)
	end)
	t.test("authoring: replace a deleted entry and preserve the other sources", function()
		local files = {
			["main.ink"] = "Start",
			["pier.ink"] = "INCLUDE main.ink\nHello",
			["bay.ink"] = "Unused",
		}
		local kept, main = Project.remove(files, "main.ink", "main.ink", "pier.ink")
		t.equal(main, "pier.ink")
		t.equal(kept[main], "Hello")
		t.equal(kept["bay.ink"], "Unused")
		t.equal(files["main.ink"], "Start")
		t.equal(#Project.compile(ink, kept, main).diagnostics, 0)
	end)
	t.test("authoring: reject invalid replacements before changing the project", function()
		local files = { a = "One", b = "Two" }
		t.equal(pcall(Project.remove, files, "a", "a", nil), false)
		t.equal(pcall(Project.remove, files, "a", "a", "a"), false)
		t.equal(pcall(Project.remove, files, "a", "a", "missing"), false)
		t.equal(files.a, "One")
	end)
	t.test("authoring: deleting the only source leaves no project", function()
		local kept, main = Project.remove({ ["story.ink"] = "One" }, "story.ink", "story.ink", nil)
		t.equal(main, "")
		t.equal(next(kept), nil)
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
	t.test("authoring: source names keep a single Ink extension", function()
		t.equal(Project.filename({}, "night", "day.INK"), "night.INK")
		t.equal(Project.filename({}, "act.2", "act.2.ink"), "act.2.ink")
		t.equal(Project.filename({}, "act.3.ink"), "act.3.ink")
		for _, name in { "a.txt", "script.lua", "story.json", "a.", "a.ink.ink", ".INK" } do
			t.equal(pcall(Project.filename, {}, name, nil), false)
			t.equal(pcall(Project.filename, {}, name, "old.ink"), false)
		end
	end)
	t.test("authoring: validate complete characters in project and file names", function()
		for _, name in { "中", "碼頭", "你", "船🚢", "cafe\u{301}" } do
			t.equal(Project.validName(name), true)
			t.equal(Project.trimName(" \t" .. name .. "  "), name)
			t.equal(Project.filename({}, " " .. name .. " "), name .. ".ink")
		end
		for _, name in { "a\0b", "a\nb", "a\127b", "a\u{85}b", "a/b", "a\\b", "\255" } do
			t.equal(Project.validName(name), false)
			t.equal(pcall(Project.filename, {}, name, nil), false)
		end
	end)
	t.test("authoring: Unicode names survive import, includes and rename", function()
		for _, stem in
			{
				"渡し場",
				"你",
				"中",
				"碼頭",
				"항구",
				"الميناء",
				"café",
				"ท่าเรือ",
				"夜🌙",
				string.rep("海", 32),
			}
		do
			local name = Project.filename({}, stem)
			t.equal(name, stem .. ".ink")
			local files, main = Project.fromFiles({
				{ name = "出発.ink", text = "INCLUDE " .. name .. "\n-> END" },
				{ name = name, text = "Hello" },
			})
			t.equal(main, "出発.ink")
			t.equal(Project.compile(ink, files, main).story ~= nil, true)
			local renamed = Project.rename(files, name, "旅.ink")
			t.equal(renamed[main], "INCLUDE 旅.ink\n-> END")
			t.equal(Project.compile(ink, renamed, main).story ~= nil, true)
		end
	end)
	t.test("authoring: reject names Studio would truncate", function()
		for _, name in
			{ string.rep("海", 33) .. ".ink", string.rep("x", 97) .. ".ink", "\255.ink" }
		do
			t.equal(pcall(Project.filename, {}, name, nil), false)
			t.equal(pcall(Project.fromFiles, { { name = name, text = "" } }), false)
		end
	end)
	local function arrows(text: string, at: number)
		local doc = Editor.scan(text)
		local h = Editing.new(text)
		Editing.selectRange(h, at, -1)
		local goal: number?
		local function move(raw: number, anchor: number?): number
			local cursor, start, nextGoal = Caret.move(
				doc,
				h.now,
				raw,
				anchor or -1,
				goal,
				function(s)
					return #s
				end,
				function(s, x)
					return math.min(#s, x)
				end
			)
			goal = nextGoal
			Editing.selectRange(h, cursor, start)
			return cursor
		end
		return move, h
	end
	t.test("caret: the second Up reaches the start and reversing remembers column four", function()
		local move, h = arrows("abcdef\nabcdef", 11)
		t.equal(move(5), 4)
		t.equal(move(1), 1)
		t.equal(move(1), 1)
		t.equal(move(9), 11)
		t.equal(move(16), 14)
		t.equal(move(8), 4)
		t.equal(#h.past, 0)
		t.equal(#h.future, 0)
	end)
	t.test("caret: vertical motion restores x through short, empty and trailing lines", function()
		local move = arrows("abcdef\nx\n\nabcdef\n", 5)
		t.equal(move(10), 9)
		t.equal(move(11), 10)
		t.equal(move(12), 15)
		t.equal(move(19), 18)
		t.equal(move(20), 18)
		t.equal(move(12), 15)
		t.equal(move(11), 10)
		t.equal(move(9), 9)
		t.equal(move(3), 5)
	end)
	t.test("caret: shift extends to the boundary then reverses past the anchor", function()
		local move, h = arrows("abcdef\nabcdef", 11)
		t.equal(move(5, 12), 4)
		t.equal(move(1, 12), 1)
		t.equal(Editing.selected(h.now), "abcdef\nabc")
		t.equal(move(9, 12), 11)
		t.equal(move(16, 12), 14)
		t.equal(Editing.selected(h.now), "def")
		t.equal(h.now.anchor, 11)
		t.equal(move(12), 11)
		t.equal(Editing.selected(h.now), "")
	end)
	t.test("caret: crossing a newline with a horizontal arrow clears the goal", function()
		local move = arrows("abcdef\nx\nabcdef", 5)
		t.equal(move(10), 9)
		t.equal(move(11), 10)
		t.equal(move(10), 9)
		t.equal(move(3), 2)
		t.equal(move(2), 1)
		t.equal(move(9), 8)
	end)
	t.test("caret: native word jumps between rows keep their destination", function()
		local move = arrows("word_a -> jump\ntest", 11)
		t.equal(move(17), 16)
		t.equal(move(12), 11)
		local indented = arrows("    foo\n   hi\n     go", 5)
		t.equal(indented(13), 12)
		t.equal(indented(21), 20)
		t.equal(indented(13), 12)
	end)
	t.test("caret: End resets x and document shortcuts skip the outside rows", function()
		local move = arrows("abcdef\nabcdef", 4)
		t.equal(move(12), 11)
		t.equal(move(15), 14)
		t.equal(move(8), 7)
		t.equal(move(17), 14)
		t.equal(move(1), 1)
	end)
	t.test("caret: one line, an empty document and bidirectional Select All", function()
		local move = arrows("abc", 2)
		t.equal(move(1), 1)
		t.equal(move(6), 4)
		local empty = arrows("", 1)
		t.equal(empty(1), 1)
		t.equal(empty(3), 1)
		for _, text in { "", "\n", "\n\n", "🌙\n", "\n-> END", "a\n\nb" } do
			local raw = Caret.input(text)
			local a, b = Caret.range(#text, 1, #raw + 1)
			t.equal(a, 1)
			t.equal(b, #text + 1)
			t.equal(string.sub(raw, a + 1, b), text)
			local c, d = Caret.range(#text, #raw + 1, 1)
			t.equal(c, b)
			t.equal(d, a)
		end
	end)
	t.test("caret: a drag from below the file keeps its anchor until it reaches text", function()
		for _, text in { "acacacac\n\nc\nac\na\nc\n", "abc\nlast", "abc\n\n", "abc👩🏽‍💻" } do
			local h = Editing.new(text)
			local bottom = #Caret.input(text) + 1
			local function drag(cursor: number, anchor: number): boolean
				Editing.selectRange(h, Caret.range(#text, cursor, anchor))
				return Caret.needsSync(h.now, cursor, anchor, true)
			end
			t.equal(drag(bottom, -1), false)
			t.equal(drag(bottom, bottom), false)
			t.equal(drag(bottom - 1, bottom), false)
			t.equal(h.now.cursor, #text + 1)
			t.equal(drag(5, bottom), true)
			t.equal(h.now.anchor, #text + 1)
			t.equal(Editing.selected(h.now), string.sub(text, 4))
			t.equal(drag(5, #text + 2), false)
			t.equal(drag(bottom, 5), true)
			t.equal(Editing.selected(h.now), string.sub(text, 4))
			t.equal(#h.past, 0)
		end
	end)
	t.test("caret: releasing in empty space puts the native cursor back inside the file", function()
		for _, text in { "", "\n", "end", "end\n", "海\n\n" } do
			local h = Editing.new(text)
			local bottom = #Caret.input(text) + 1
			for _, anchor in { -1, bottom, bottom - 1 } do
				Editing.selectRange(h, Caret.range(#text, bottom, anchor))
				t.equal(Caret.needsSync(h.now, bottom, anchor, true), false)
				t.equal(Caret.needsSync(h.now, bottom, anchor, false), true)
				t.equal(Caret.needsSync(h.now, #text + 2, -1, false), false)
				t.equal(Editing.selected(h.now), "")
			end
		end
	end)
	t.test("caret: outside backspace and delete preserve all real line breaks", function()
		for _, text in { "", "\n", "\n\n", "👩🏽‍💻", "\n\nhello\n", "x\n\n" } do
			t.equal(Caret.read(text, text .. "\n\n", 1), text)
			t.equal(Caret.read(text, "\n" .. text .. "\n", #text + 2), text)
			t.equal(Caret.read(text, "\n" .. text, #text + 2), text)
			t.equal(Caret.read("\n" .. text, Caret.input(text), 2), text)
			t.equal(Caret.read(text .. "\n", Caret.input(text), #text + 2), text)
			t.equal(Caret.read("", Caret.input(text), #text + 2), text)
		end
	end)
	t.test("caret: width and hit testing use visual positions, never byte columns", function()
		local family = "👩🏽‍💻"
		local text = "\t\n" .. family .. "a\nabcdef"
		local doc = Editor.scan(text)
		local h = Editing.new(text)
		Editing.selectRange(h, 2, -1)
		local at, anchor, goal = Caret.move(doc, h.now, 4 + #family, -1, nil, function(line)
			t.equal(line, "\t")
			return 4
		end, function(line, x)
			t.equal(line, family .. "a")
			t.equal(x, 4)
			return #family
		end)
		t.equal(at, 3 + #family)
		t.equal(anchor, at)
		t.equal(goal, 4)
		t.equal(string.sub(text, at, at), "a")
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
	t.test("editor: selection counts joined emoji as Unicode code points", function()
		for _, pair in
			{
				{ "👩🏽‍💻", 4 },
				{ "🏳️‍🌈", 4 },
				{ "🇹🇼", 2 },
				{ "1️⃣", 3 },
			}
		do
			local token = tostring(pair[1])
			local text = "A" .. token .. "B"
			local count, lines = Editor.selection(Editor.scan(text), text, #text, 2)
			t.equal(count, pair[2])
			t.equal(lines, 1)
		end
	end)
	t.test("editor: partial grapheme matches cannot split a joined emoji", function()
		local text = "👩‍💻👩"
		local inside = { [#"👩" + 1] = true, [#"👩‍" + 1] = true }
		local hits = Search.matches(text, "👩", true, false, inside)
		t.equal(#hits, 1)
		t.equal(Search.replaceAll(Editing.new(text).now, hits, #"👩", "A").text, "👩‍💻A")
		t.equal(#Search.matches(text, "💻", true, false, inside), 0)
		t.equal(Search.matches(text, "👩‍💻", true, false, inside)[1], 1)
	end)
	t.test("editor: selection counts Unicode characters in either direction", function()
		local text = "渡🌙e\u{301}\na\n"
		local doc = Editor.scan(text)
		local function check(a: number, b: number, chars: number, lines: number)
			local count, rows = Editor.selection(doc, text, a, b)
			t.equal(count, chars)
			t.equal(rows, lines)
		end
		check(1, 1, 0, 0)
		check(1, -1, 0, 0)
		check(4, 1, 1, 1)
		check(4, 8, 1, 1)
		check(8, 11, 2, 1)
		check(11, 12, 1, 1)
		check(1, 12, 5, 1)
		check(13, 1, 6, 2)
		check(1, #text + 1, 7, 2)
	end)
	t.test("authoring: naming prompts prefill only the actual project name", function()
		t.equal(Project.nameInput(nil), "")
		t.equal(Project.nameInput(""), "")
		t.equal(Project.nameInput("  "), "")
		for _, name in { "main", "Untitled", "夜の港 🌙" } do
			t.equal(Project.nameInput(name), name)
		end
	end)
	t.test("authoring: a pending project rename tracks the original name until reverted", function()
		local first = Project.renameOrigin(nil, "Pier", "港町")
		t.equal(first, "Pier")
		local second = Project.renameOrigin(first, "港町", "Pier 2")
		t.equal(second, "Pier")
		t.equal(Project.renameOrigin(second, "Pier 2", "Pier"), nil)
		t.equal(Project.renameOrigin(nil, "Pier", "Pier"), nil)
		t.equal(Project.renameOrigin(nil, nil, "Untitled"), "")
		t.equal(Project.renameOrigin("", "Untitled", "Pier"), "")
	end)
	t.test("authoring: project and draft titles never fall back to the entry filename", function()
		t.equal(Project.title("The Last Ferry"), "The Last Ferry")
		t.equal(Project.title("夜の港 🌙"), "夜の港 🌙")
		t.equal(Project.title(nil), "Untitled")
		t.equal(Project.title("  "), "Untitled")
		Language.use("zh_TW")
		local title = Project.title("")
		Language.use("en_US")
		t.equal(title, "未命名")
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
	t.test("libraries: ownership is clear without color in every language", function()
		for locale in Language.all do
			Language.use(locale)
			local seen = {}
			for _, key in { "updatesWith", "externalLib", "manualLib", "customLib" } do
				local label = Language.text(key)
				assert(not seen[label], locale)
				seen[label] = true
			end
			for _, manager in { "InkStudio", "Wally", "pesde", "npm / roblox-ts", "Roblox" } do
				local label = Language.text("managedBy", { manager = manager })
				assert(string.find(label, manager, 1, true) and not seen[label], locale)
				seen[label] = true
			end
		end
		Language.use("en")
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
		-- UTF-16 without a byte order mark, Latin-1 and half a UTF-16 character
		for _, text in { "a\0b\0", "caf\233", "\255\254a\0\61\216" } do
			t.throws("UTF-8 in 'a.ink'", function()
				Project.fromFiles({ { name = "a.ink", text = text } })
			end)
		end
	end)
	t.test("authoring: files with a byte order mark are read in their encoding", function()
		local function units(text: string, size: number, little: boolean): string
			local out = {}
			for _, point in utf8.codes(text) do
				local list = { point }
				if size == 2 and point > 0xFFFF then
					local rest = point - 0x10000
					list = { 0xD800 + rest // 0x400, 0xDC00 + rest % 0x400 }
				end
				for _, unit in list do
					local bytes = {}
					for k = 1, size do
						bytes[if little then k else size + 1 - k] = string.char(unit % 256)
						unit //= 256
					end
					table.insert(out, table.concat(bytes))
				end
			end
			return table.concat(out)
		end
		local text = "Caf\195\169 \230\176\180 \240\159\145\169\r\n-> END\n"
		local clean = "Caf\195\169 \230\176\180 \240\159\145\169\n-> END\n"
		for _, decode in { Encoding.decode, CliEncoding.decode } do
			t.equal(decode(text), text)
			t.equal(decode("\239\187\191" .. text), text)
			t.equal(decode("\255\254" .. units(text, 2, true)), text)
			t.equal(decode("\254\255" .. units(text, 2, false)), text)
			t.equal(decode("\255\254\0\0" .. units(text, 4, true)), text)
			t.equal(decode("\0\0\254\255" .. units(text, 4, false)), text)
			t.equal(decode(""), "")
			t.equal(decode("\255\254"), "")
			-- A lone surrogate, an odd length, a value past the last code point
			t.equal(decode("\255\254\0\220"), nil)
			t.equal(decode("\255\254a"), nil)
			t.equal(decode("\255\254\0\0\0\0\17\0"), nil)
			t.equal(decode("caf\233"), nil)
		end
		local files = Project.fromFiles({
			{ name = "main.ink", text = "\255\254" .. units(text, 2, true) },
		})
		t.equal(files["main.ink"], clean)
	end)
	t.test("authoring: stored text has no byte order mark and one kind of line ending", function()
		t.equal(Project.text("a.ink", "\239\187\191a\r\nb\rc\n"), "a\nb\nc\n")
		t.equal(Project.text("a.ink", "\239\187\191"), "")
		t.equal(Project.text("a.ink", "水\r\n👩‍💻"), "水\n👩‍💻")
		-- Only a mark at the start is one. Elsewhere the character is content.
		t.equal(Project.text("a.ink", "a\239\187\191"), "a\239\187\191")
		t.throws("UTF-8 in 'b.ink'", function()
			Project.text("b.ink", "\239\187\191\255")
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
	t.test("preview: choices append to the transcript and ignore input while busy", function()
		local session = play(Project.example)
		local first = session.lines[1]
		local chosen = session.story.currentChoices[1].text
		Preview.choose(session, 1)
		Preview.choose(session, 2)
		while session.busy do
			Preview.tick(session)
		end
		t.equal(#session.path, 1)
		t.equal(session.lines[1], first)
		t.equal(first.tags[1], "dusk")
		t.equal(session.lines[2].text, "› " .. chosen)
		t.equal(session.lines[3].tags[1], "crossing")
	end)
	t.test("preview: line and choice tags stay separate through a replay", function()
		local source = [[The ferry is here. # place: pier # dusk
* [Board # cost: 3 # ticket]
    Welcome! # speaker: Captain
    -> END
]]
		local session = play(source)
		t.same(session.lines[1].tags, { "place: pier", "dusk" })
		t.same(session.story.currentChoices[1].tags, { "cost: 3", "ticket" })
		Preview.choose(session, 1)
		while session.busy do
			Preview.tick(session)
		end
		for _, run in { session, play(source, session.path) } do
			t.equal(run.failure, nil)
			t.equal(run.path[1].text, "Board")
			t.same(run.lines[2].tags, { "cost: 3", "ticket" })
			t.same(run.lines[3].tags, { "speaker: Captain" })
		end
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
