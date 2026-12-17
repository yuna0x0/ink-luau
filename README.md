<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://github.com/yuna0x0/ink-luau/raw/main/assets/branding/ink-luau-full-logo-dark.svg">
    <img src="https://github.com/yuna0x0/ink-luau/raw/main/assets/branding/ink-luau-full-logo-light.svg" alt="ink-luau" width="480">
  </picture>
</h1>

A community-made port of [ink](https://github.com/inkle/ink), inkle's narrative scripting language, to Luau. It runs in Roblox and in standalone Luau runtimes such as Lune and the Luau CLI.

Compile ink source directly in Luau, load story JSON from inklecate or Inky, write and play stories in the Studio plugin, or run them in a multiplayer Roblox game with saves and a dialogue UI.

**[Documentation](https://ink-luau.yuna0x0.com)** | **[Playground](https://ink-luau.yuna0x0.com/playground/)** | **[Roblox Creator Store][store]** | **[Downloads][release]**

[release]: https://github.com/yuna0x0/ink-luau/releases/tag/v0.1.0
[store]: https://create.roblox.com/store/asset/105686613314193

![The ink editor in Roblox Studio, with a story on the left and its preview on the right](https://github.com/yuna0x0/ink-luau/raw/main/site/src/assets/screenshots/editor.webp)

Ported version: ink 1.2.1 plus one commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)). Story format 21 (18 and later can be loaded), save format 10.

## Use

For the compiler and runtime, copy `src` into your project as `ink`. In Roblox, put [ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) in `ReplicatedStorage` or build it with `rojo build default.project.json -o ink.rbxm`.

| Package manager | Install the compiler and runtime |
| --- | --- |
| [Wally](https://wally.run/package/yuna0x0/ink) | Add `ink = "yuna0x0/ink@0.1.0"` under `[dependencies]` and run `wally install` |
| [pesde](https://pesde.dev/packages/yuna0x0/ink) | Run `pesde add yuna0x0/ink` in a Luau or Roblox project, then `pesde install` |
| [npm](https://www.npmjs.com/package/@yuna0x0/ink-luau) | Run `npm install @yuna0x0/ink-luau` in your [roblox-ts](#roblox-ts) project |

For a multiplayer game, [InkRoblox](#roblox-games) includes the ink module. The [Studio plugin](#roblox-studio-plugin) is a separate editor.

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

### 1. Roblox Creator Store

Open ink-luau in the [Roblox Creator Store][store] and select **Install** on the plugin page in Studio.

### 2. Local installation

1. Download [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) or run `rojo build plugin.project.json -o InkStudio.rbxm` from the repository root.
2. Copy `InkStudio.rbxm` to Studio's local Plugins folder and restart Studio.

### Write and test a story

1. In Studio, open **ink** from the Plugins toolbar while editing a place.
2. Choose **Open example**. In the **Play** panel, select **Show a ticket**.
3. Choose **Back**, then **Stay on the pier** to see the other ending.
4. In `main.ink`, change “The ferry slips into the fog.” Watch the preview update.

For your own story, choose **Project > New project** for a blank `main.ink` or [import existing files](https://ink-luau.yuna0x0.com/roblox/studio-plugin/#open-or-create-a-project).

### Save and reopen

1. Choose **Save project to place**. Name the project if prompted.
2. **Save the place in Studio** to keep your changes.
3. To reopen it, choose **Project > Open project** in ink and select the saved project.

Studio can close without warning about unsaved edits in ink. To [recover a draft](https://ink-luau.yuna0x0.com/roblox/studio-plugin/#save-and-recover-a-project), check **Project > Local drafts** on the same device.

If the name matches a saved project, choose **Save as…** to keep both. **Overwrite** removes files missing from the draft.

<details>
<summary>Load a story with the standalone ink module</summary>

Install `ink` in `ReplicatedStorage`. In a server script, replace `Ferry` with your project name. The loop joins the numbered parts of large stories.

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
local compiled = game:GetService("ServerStorage").InkStories["Ferry"].Compiled
local parts = { compiled.Value }
for i = 2, #compiled:GetChildren() + 1 do
	parts[i] = compiled[tostring(i)].Value
end
local story = ink.Story.new(table.concat(parts))
```

</details>

## Roblox games

`InkRoblox` runs a story for every player on the server and shows it on their client. Download [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) or build it with `rojo build roblox.project.json -o InkRoblox.rbxm` and put the model in `ReplicatedStorage`. It contains the ink module.

On the server:

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- A project saved by the Studio plugin, or any compiled story as JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories["Ferry"]),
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

### Try the ferry example

Play [The Last Ferry on Roblox](https://www.roblox.com/games/94600732641238) or open [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl) in Studio and press **Play**. To build it from source, run `rojo build example.project.json -o Ferry.rbxl`. The server builds the pier when the game starts.

Talk to the captain, buy a ticket from the clerk for three coins, then talk to the captain again. The ticket in your backpack unlocks a new reply. Studio keeps story progress in memory for the current playtest.

The **Talk** prompt, speaker names, dialogue and choices follow the player's language. The place includes [translations in all 15 editor languages](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv), with English as the fallback. To try another language in Studio, set **Test > Player Emulator > Enable Test Profile** and choose a locale before pressing **Play**.

## roblox-ts

The [npm package](https://www.npmjs.com/package/@yuna0x0/ink-luau) includes the compiler, runtime and TypeScript declarations.

```sh
npm install @yuna0x0/ink-luau
```

To install from source, run `pnpm pack --out ink.tgz` in this repository. Copy `ink.tgz` to your game folder and run `pnpm add ./ink.tgz` there.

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
