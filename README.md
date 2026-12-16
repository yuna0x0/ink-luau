<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://github.com/yuna0x0/ink-luau/raw/main/assets/branding/ink-luau-full-logo-dark.svg">
    <img src="https://github.com/yuna0x0/ink-luau/raw/main/assets/branding/ink-luau-full-logo-light.svg" alt="ink-luau" width="480">
  </picture>
</h1>

A community-made port of [ink](https://github.com/inkle/ink), inkle's narrative scripting language, to Luau. It runs in Roblox and in standalone Luau runtimes such as Lune and the Luau CLI.

Compile ink source directly in Luau, load story JSON from inklecate or Inky, write and play stories in the Studio plugin, or run them in a multiplayer Roblox game with saves and a dialogue UI.

**[Documentation](https://ink-luau.yuna0x0.com)** | **[Playground](https://ink-luau.yuna0x0.com/playground/)**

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

## Roblox Studio plugin

Build the plugin with `rojo build plugin.project.json -o InkStudio.rbxm`. Copy `InkStudio.rbxm` to Studio's local Plugins folder, restart Studio and open **ink** from the Plugins toolbar in edit mode.

- The plugin uses the language of Studio (**File > Studio Settings**, **Language**): German, English, Spanish, French, Indonesian, Italian, Japanese, Korean, Polish, Brazilian Portuguese, Thai, Turkish, Vietnamese, and Simplified and Traditional Chinese. Other languages show English. Restart Studio after a change. Messages of the ink compiler are in English.
- Try the example, click **New** to start a story or **Import** to select UTF-8 `.ink` files. Select the main file and all its includes together. Filenames must be unique across folders. The plugin starts with `main.ink` if present, otherwise the first file. Select a tab and click **Set main** to change it.
- The preview updates after a pause in typing. Click a suggestion to insert it or a diagnostic at the bottom to jump to its line. The line and column of the cursor are in the bottom corner. Use **Play** to choose a path, **Back** to revisit a choice and **State** to inspect variables. Preview supports ink fallbacks for external functions. It has no game bindings.
- The tabs are the open files. **×** closes a tab, and the file stays in the project. The list button before the tabs shows all files: open, rename or delete one there. **+** adds a file and includes it in the main file. The main file cannot be deleted.
- Click **Save to place** after a successful compile, then save the place in Studio. Edits stay in memory until you save. The original files on disk stay unchanged.
- Saved ink files are in the Explorer under `ServerStorage.InkStories`. Double-click a file to open it in the ink editor. While the editor is open, selecting a file also shows it. The files appear as module scripts, so Studio can ask you to allow the plugin to add scripts. They contain no code. To open the editor with a key, assign one to **Open ink editor** under **File > Customize Shortcuts**.
- If you have unsaved changes, selecting another project does not replace them, and a double-click asks first. You can also select source `StringValue` instances outside `InkStories` and open them as a new project.

Each project stores the ink files under `Sources` and the JSON in `Compiled`. Large values continue in numbered children. For a project named `main`, load the story from a server script with the ink module installed in `ReplicatedStorage`.

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
local compiled = game:GetService("ServerStorage").InkStories.main.Compiled
local parts = { compiled.Value }
for i = 2, #compiled:GetChildren() + 1 do
	parts[i] = compiled[tostring(i)].Value
end
local story = ink.Story.new(table.concat(parts))
```

## Roblox games

`InkRoblox` runs a story for every player on the server and shows it on their client. Build it with `rojo build roblox.project.json -o InkRoblox.rbxm` and put the model in `ReplicatedStorage`. It contains the ink module.

On the server:

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- A project saved by the Studio plugin, or any compiled story as JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	-- Optional: keeps the story of each player
	store = game:GetService("DataStoreService"):GetDataStore("Stories"),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Starts at the knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

On the client:

```luau
local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)

local client
local view = DialogueView.new({
	parent = game:GetService("Players").LocalPlayer.PlayerGui,
	onChoose = function(index)
		client:Choose(index)
	end,
})
client = Client.new({
	onTurn = function(turn)
		view:Show(turn)
	end,
	onStop = function()
		view:Hide()
	end,
})
```

- Bind a function with `true` as the last argument only if it changes nothing in the game. ink can call such a function before its line is shown.
- The tag `# speaker: Captain` shows a name above the text. `onLine` of the view receives each line with its tags, for animations, sounds or the camera. `onType` receives each character as it appears, for a typing sound.
- `DialogueView` works with mouse, touch, keyboard and gamepad. It is a sample: copy and change it, or show the turns in a UI of your own.
- Text that a player typed has to pass Roblox's text filter before the story shows it to others.

To translate a story, mark lines and choices with a key, and pass variables with `arg`:

```
You have {coins} coins. # loc: purse # arg coins: {coins}
```

`lune run tools/lune/strings story.ink.json strings.csv` writes a table that Roblox can import as a `LocalizationTable`. Run it again after a change to the story: it keeps the translations. On the client, pass `translate` to the view:

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()
-- In the options of DialogueView.new
translate = function(item)
	return Localisation.translate(translator, item)
end,
```

![A conversation with a captain in a Roblox game, with three choices](https://github.com/yuna0x0/ink-luau/raw/main/site/src/assets/screenshots/game.webp)

The example place has two characters, a shop, an item in the backpack, a typing sound and a camera that follows the speaker. Build it with `rojo build example.project.json -o example.rbxl`, open it in Studio and press Play.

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
