---
title: Translations
description: Translate lines and choices with Roblox localisation tables.
sidebar:
  order: 4
---

## Mark the texts

Give a line or a choice a key with the tag `loc`, and pass its variables with `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Collect them

[Compile the story](../../guides/command-line/), then write a table:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

A variable is a `{name}` in the table, and a translation can put it elsewhere in the sentence. Add a column for each language and import the file as a `LocalizationTable` in Studio. Run the command again after a change to the story: it keeps the translations.

## Show them

On the client, pass `translate` to the [dialogue box](../dialogue/):

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` uses the language of the local player and waits until the tables are loaded. A text without a key or a translation is shown as the story has it.
