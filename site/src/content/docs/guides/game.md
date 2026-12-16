---
title: Connect a story to a game
description: Call the game from the story, and read or change the story from the game.
sidebar:
  order: 3
---

| To | Use |
| --- | --- |
| Call the game from the story | [External functions](#external-functions) |
| Say how a line is presented | [Tags](#tags) |
| Share values | [Variables](#variables) |
| Ask the story something | [Functions of the story](#functions-of-the-story) |

## External functions

Declare the function in the story. A function in ink with the same name is its fallback, for places where the game is missing, such as a preview:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Bind the Luau function before the first `Continue`:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

The function gets the arguments directly, and can return a number, text, boolean or list. It should not yield, because the story is in the middle of a step.

### Functions without effects

The story runs a little ahead of the line that it shows, to find out whether the next text belongs to the same line. By default, an external function is not called early. Pass `true` as the last argument for a function that only returns a value. It can then be called earlier and more than once:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Use the default for everything that changes the game.

### Fallbacks

Set `story.allowExternalFunctionFallbacks = true` to use the ink functions for everything that is not bound. Otherwise, the first `Continue` gives an error for a missing function.

## Tags

`currentTags` has the tags of the current line, `choice.tags` those of a choice, `globalTags` those at the top of the story. A tag is text without a fixed form. A common one is a name with a value:

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

Tags can hold values of the story, such as `# mood: {mood}`.

## Variables

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Only variables that the story declares with `VAR` or `LIST` can be set or observed. An observer is called once after `Continue`, with the last value.

## Functions of the story

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

This calls `=== function price(item)` of the story. The second value is the text that the function printed.

## Security

- A story can only call functions that the game binds. The runtime does not run code from a story or a save, and does not look up globals by name.
- Check the arguments of a function that has a lasting effect, as you do with other input.
- In a multiplayer game, run the story on the server. See [Roblox games](../../roblox/games/).
