# ink-luau

A community-made port of [ink](https://github.com/inkle/ink), inkle's narrative scripting language, to Luau. It runs in Roblox and in standalone Luau runtimes such as Lune and the Luau CLI.

It plays stories that were compiled to JSON by the official ink compiler (inklecate or Inky). It cannot compile `.ink` files.

Ported version: ink 1.2.1 plus one commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)). Story format 21 (18 and later can be loaded), save format 10.

## Use

Copy `src` into your project as `ink`, or build a model with `rojo build default.project.json -o ink.rbxm`.

```luau
local ink = require("./ink")

local story = ink.Story.new(json) -- the text of the compiled story

story.onError = function(message, errorType)
	warn(errorType, message)
end

story:BindExternalFunction("giveItem", function(name)
	print("give", name)
end)

while story.canContinue do
	print(story:Continue(), story.currentTags)
end

for _, choice in story.currentChoices do
	print(choice.index, choice.text)
end
story:ChooseChoiceIndex(1)

story.variablesState.health = 10
local saved = story.state:ToJson()
story.state:LoadJson(saved)
```

The names are those of the C# runtime, so [Running Your Ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) applies. Differences:

- The index of the first choice is 1.
- Events are fields that hold one function.
- Whole numbers become ink integers. `ink.float(3)` makes a float.
- `EvaluateFunction` returns the result and the printed text.

Load only saves that come from your own storage: a save can set any variable of the story.

## Build and test

Install the tools with [Rokit](https://github.com/rojo-rbx/rokit), then:

```sh
rokit install
lune run tests/run
luau tests/run.luau
```

## License

MIT. See `LICENSE` and `THIRD-PARTY-NOTICES.md`.

This is a community-made port of ink, not affiliated with or endorsed by inkle, Roblox or the Luau team. Luau is a trademark of Roblox Corporation.
