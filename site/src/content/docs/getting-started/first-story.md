---
title: First story
description: Compile a story, print its lines and make a choice.
sidebar:
  order: 3
---

This program compiles a story and plays it to its end. It always makes the first choice.

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- Raises an error if the source is not valid
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

It prints:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Every story is played with this loop:

1. While [`canContinue`](../../reference/story/#cancontinue) is true, [`Continue`](../../reference/story/#continue) returns the next line, which ends with a line break.
2. Then [`currentChoices`](../../reference/story/#currentchoices) has the choices of the player. Without any, the story has ended.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) makes a choice, and the story can continue.

## Compile once

A game usually ships the compiled story instead of its source. `story:ToJson()` returns it, and the [`compile` command](../../guides/command-line/) writes it to a file:

```luau
local story = ink.Story.new(json)
```

Next, see how to [connect a story to a game](../../guides/game/), or how to run one for every player of a [Roblox game](../../roblox/games/).
