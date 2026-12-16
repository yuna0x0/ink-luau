---
title: Play a story
description: Read lines and choices, save the progress and keep the game responsive.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

The names are those of the C# runtime, so inkle's [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) also applies.

## Differences from C#

- The index of the first choice is 1. Saves keep the numbers of C#, so they work in both.
- Events such as `onError` are fields that hold one function.
- A whole Luau number becomes an ink integer. See [Numbers and lists](../values/).
- `EvaluateFunction` returns the result and the printed text.

## Handle errors

Set `onError` to receive the errors and warnings of the story. Without it, `Continue` raises a Luau error for them.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

After an `"Error"`, the current flow of the story stops. After a `"Warning"`, it goes on.

## Start at a knot

`ChoosePathString` goes to a knot or a stitch. Further arguments are passed to its parameters:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Save and load

`story.state` is the progress of the player:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

The save has the variables, visit counts, flows and current choices, but not the story itself. An invalid save raises an error and leaves the state as it was.

:::caution
Load only saves that come from your own storage. A save can set any variable of the story.
:::

## Limit the time

A story can have long calculations, or a loop without an end. `ContinueAsync` stops after a number of milliseconds and goes on with the same line at the next call:

```luau
-- Once per frame
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` stays true until the line is complete.

## Flows

Flows are separate positions in the same story that share its variables, for example two conversations at the same time:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
