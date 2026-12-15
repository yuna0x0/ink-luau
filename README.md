# ink-luau

A community-made port of [ink](https://github.com/inkle/ink), inkle's narrative scripting language, to Luau. It runs in Roblox and in standalone Luau runtimes such as Lune and the Luau CLI.

Compile ink source directly in Luau or load story JSON from inklecate or Inky.

Ported version: ink 1.2.1 plus one commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)). Story format 21 (18 and later can be loaded), save format 10.

## Use

Copy `src` into your project as `ink`, or build a model with `rojo build default.project.json -o ink.rbxm`.

### Compile a story

```luau
local ink = require("./ink")
local source = [[
The ferry is here.
* [Board] You step aboard.
* [Wait] You stay on the pier.
- -> END
]]

local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile()` returns a playable story. It raises an error on invalid source. To receive diagnostics, set `errorHandler = function(message, severity) ... end` in the options. The severity is `"Error"`, `"Warning"` or `"Author"`. With a handler, compilation returns `nil` on error. Set `countAllVisits = true` to record visits even when the story never reads those counts.

For `INCLUDE`, pass a `fileHandler` with two methods. `fileHandler:ResolveInkFilename(name)` returns a path or key. `fileHandler:LoadInkFileContents(key)` returns its ink source. The library has no filesystem access.

To compile a file from this repository with Lune, run

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

The first command writes `ferry.ink.json`. The second counts all visits and sets the output path. The command resolves includes relative to the main file's directory. Use trusted source files.

### Play a story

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

## roblox-ts

The npm package `@yuna0x0/ink-luau` contains the compiler, runtime and TypeScript declarations. To use it before publication, run `pnpm pack --out ink.tgz` in this repository, then `pnpm add /path/to/ink.tgz` in your game.

Add `"node_modules/@yuna0x0"` alongside `"node_modules/@rbxts"` in `compilerOptions.typeRoots` in `tsconfig.json`. Map both scopes under `ReplicatedStorage.rbxts_include` in the Rojo project file.

```json
{
	"node_modules": {
		"$className": "Folder",
		"@rbxts": { "$path": "node_modules/@rbxts" },
		"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
	}
}
```

```ts
import ink from "@yuna0x0/ink-luau";

const story = new ink.Story(json);
while (story.canContinue) {
	print(story.Continue(), story.currentTags);
}

const first = story.currentChoices[0];
if (first !== undefined) {
	story.ChooseChoiceIndex(first.index);
}
```

For ink source, use `const story = new ink.Compiler(source).Compile()` and check that `story !== undefined` before playing.

TypeScript arrays start at 0. The first choice's `index` is 1. Pass it to `ChooseChoiceIndex` unchanged. For an ink function, use `const [result, text] = story.EvaluateFunction("add", 1, 2)` to read both return values.

## Build and test

Install the tools with [Rokit](https://github.com/rojo-rbx/rokit), then run the tests.

```sh
rokit install
lune run tests/run
luau tests/run.luau
```

To run the same suite in Roblox Studio, build the test place with `rojo build test.project.json -o test.rbxl`. Open `test.rbxl` in Studio, press Run and check the Output window for the test count and any failures.

For the roblox-ts example, run `pnpm install --frozen-lockfile` and `pnpm test:roblox-ts`. The test packs the npm module, installs it in a separate project and builds `build/ink-roblox-ts.rbxl`. Run that place in Studio to check the example.

## License

MIT. See `LICENSE` and `THIRD-PARTY-NOTICES.md`.

This is a community-made port of ink, not affiliated with or endorsed by inkle, Roblox or the Luau team. Luau is a trademark of Roblox Corporation.
