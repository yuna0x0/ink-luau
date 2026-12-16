---
title: Compile a story
description: Compile ink source, handle errors and include other files.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` returns a [`Story`](../../reference/story/) that is ready to play. `ToJson` returns the compiled story in the format of the official compiler, so that other ink runtimes can load it.

All options are in the [API reference](../../reference/compiler/#compileroptions).

## Errors and warnings

Without a handler, an error in the source is raised as a Luau error. With an `errorHandler`, messages go there and `Compile` returns `nil` after an error:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

The severity is `"Error"`, `"Warning"`, or `"Author"` for a `TODO:` line. The compiler stops at the first error.

## Include other files

The library does not read files. For `INCLUDE`, pass a `fileHandler` with two methods:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Turns the name after INCLUDE into a path or key
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

The [`compile` command](../command-line/#compile) and the [Studio plugin](../../roblox/studio-plugin/) do this for you.

## Count all visits

The compiled story counts visits only to knots and stitches whose count the story uses. Set `countAllVisits = true` if the game reads counts with [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
