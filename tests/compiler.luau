--!strict

--[[
ink-luau | https://github.com/yuna0x0/ink-luau
SPDX-License-Identifier: MIT
Copyright (c) 2026 yuna0x0
See LICENSE in the root of the source tree.
]]

local harness = require("./harness")

return function(ink: any, t: harness.Harness)
	local function compile(text: string, options: any?)
		return ink.Compiler.new(text, options):Compile()
	end

	t.test("compiler: each compile creates a separate story", function()
		local compiler = ink.Compiler.new("VAR n = 1\n~ n++\n{n}\n* [Next] Done.")
		local one, two = compiler:Compile(), compiler:Compile()
		t.equal(one:Continue(), "2\n")
		t.equal(two.variablesState.n, 1)
		t.equal(two:Continue(), "2\n")
		one:ChooseChoiceIndex(1)
		t.equal(one:Continue(), "Done.\n")
		t.equal(two.currentChoices[1].text, "Next")
	end)

	t.test("compiler: source positions after comments and CRLF", function()
		t.throws("ERROR: 'main.ink' line 4: Unresolved target 'missing'", function()
			compile(
				"\239\187\191First\r\n/* two\r\nlines */\r\n-> missing",
				{ sourceFilename = "main.ink" }
			)
		end)
	end)

	t.test("compiler: report notes, warnings and errors", function()
		local kinds = {}
		local messages = {}
		local options = {
			errorHandler = function(message: string, severity: string)
				table.insert(kinds, severity)
				table.insert(messages, message)
			end,
		}
		local story = compile("TODO: check text\n* [] blank\n- -> END", options)
		t.equal(story ~= nil, true)
		t.equal(compile("{missing}", options), nil)
		t.same(kinds, { "Author", "Warning", "Error" })
		t.equal(messages[1], "TODO: line 1: check text")
		t.equal(messages[3], "ERROR: line 1: Unresolved variable 'missing'")
	end)

	t.test("compiler: nested includes and diagnostics", function()
		local files: { [string]: string } =
			{ ["dir/a.ink"] = "INCLUDE b.ink", ["dir/b.ink"] = "Hello" }
		local options = {
			fileHandler = {
				ResolveInkFilename = function(_, name: string)
					return "dir/" .. name
				end,
				LoadInkFileContents = function(_, path: string)
					return files[path]
				end,
			},
		}
		local function read()
			return compile("INCLUDE a.ink", options)
		end
		t.equal(read():Continue(), "Hello\n")
		files["dir/b.ink"] = "\n~ x = 1"
		t.throws("'dir/b.ink' line 2", read)
		files["dir/b.ink"] = "INCLUDE a.ink"
		t.throws("Recursive INCLUDE", read)
		files["dir/b.ink"] = "INCLUDE absent.ink"
		t.throws("Could not load include", read)
	end)

	t.test("compiler: includes share the entry file's globals", function()
		local shop = "=== shop ===\n~ coins -= 2\n{coins}\n-> END"
		local function build()
			return compile("VAR coins = 5\nINCLUDE shop.ink\n-> shop", {
				sourceFilename = "main.ink",
				fileHandler = {
					ResolveInkFilename = function(_, name: string)
						return name
					end,
					LoadInkFileContents = function(_, name: string)
						t.equal(name, "shop.ink")
						return shop
					end,
				},
			})
		end
		local story = build()
		t.equal(story:ContinueMaximally(), "3\n")
		t.equal(story.variablesState.coins, 3)
		shop = "VAR coins = 9\n" .. shop
		t.throws("'shop.ink' line 1: Duplicate declaration 'coins'", build)
	end)

	t.test("compiler: separate knots and stitches can reuse a temp name", function()
		local story = compile([[
VAR coins = 5
-> shop
=== shop ===
= buy
~ temp amount = 12
{amount}
-> sell
= sell
~ temp amount = 44
{amount}
-> home
=== home ===
~ temp amount = 33
{amount}
-> END
]])
		t.equal(story:ContinueMaximally(), "12\n44\n33\n")
		local names = {}
		for name in story.variablesState do
			table.insert(names, name)
		end
		t.same(names, { "coins" })
	end)

	t.test("compiler: multiline lists and repeated constants", function()
		local story = compile(
			"LIST Cards =\n ace, (two),\n three\nCONST N = 2\nCONST N = 2\n{Cards} {N}\n{!hello}"
		)
		t.equal(story:ContinueMaximally(), "two 2\nhello\n")
	end)

	t.test("compiler: loose end warnings point to each unterminated branch", function()
		local lines = {}
		local source = "== knot\n* one\n* two\n  more\n== other\ntext\nTODO: finish"
		compile(source, {
			errorHandler = function(message: string, severity: string)
				if severity == "Warning" then
					table.insert(lines, string.match(message, "line (%d+)"))
				end
			end,
		})
		t.same(lines, { "2", "4" })
	end)

	local invalid = {
		{ "CONST x = 1\nCONST x = 2", "Conflicting constant" },
		{ "CONST x = x", "constant initial value" },
		{ "{true:\n * unfinished\n}", "explicitly divert" },
		{ "INCLUDE scene.ink", "requires a file handler" },
		{ "{true: unfinished", "Expected closing" },
		{ "{1 + }", "Expected expression" },
		{ "~ temp n = 1\n~ temp n = 2", "Duplicate variable" },
		{ "VAR n = 1\n-> shop\n=== shop ===\n~ temp n = 2\n-> END", "Duplicate variable" },
		{ "VAR x = 1\nVAR x = 2", "Duplicate declaration" },
		{ "LIST x = a, a", "Duplicate list item" },
		{ "LIST x = a\nLIST y = a\n{a}", "Ambiguous list item" },
		{ "VAR x = (unknown, item)", "Unknown or ambiguous list item" },
		{ "VAR x = RANDOM(1, 2)", "constant initial value" },
		{ 'VAR x = "{3}"', "plain text" },
		{ "EXTERNAL square(x)\n{square()}", "Expected 1 arguments" },
		{ "{RANDOM(1)}", "Expected 2 arguments" },
		{ "{missing()}", "Unknown function" },
		{ "== function f(x,x)", "Duplicate argument" },
		{ "== function f()\n* choice", "cannot contain choices" },
		{ "== function f()\n-> END", "may not contain diverts" },
		{ "== function f()\n= stitch", "Functions cannot be stitches" },
		{ "== knot\n~ return", "only be used in functions" },
		{ "~ set(1)\n== function set(ref n)\n~ n = 2", "Expected a variable" },
		{ "-> target(1)\n== target\n-> DONE", "Expected 0 arguments" },
		{ "->", "Expected a divert target" },
		{ "<-", "Expected a divert target" },
		{ "-> a(-> b)\n== a(dest)\n-> dest\n== b\n-> DONE", "Mark the divert parameter" },
		{ "== a\n== a", "Duplicate flow" },
		{ "VAR knot = 1\n== knot", "conflicts with a declaration" },
		{ "- (here)\n- (here)", "Duplicate label" },
		{ "{true:yes|no|again}", "Unexpected branch after else" },
		{ string.rep("{", 130) .. string.rep("}", 130), "Nesting is too deep" },
	}
	for i, example in invalid do
		t.test(`compiler: reject invalid source {i}`, function()
			t.throws(example[2], function()
				compile(example[1])
			end)
		end)
	end
end
