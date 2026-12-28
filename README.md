<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://github.com/yuna0x0/ink-luau/raw/main/assets/branding/ink-luau-full-logo-dark.svg">
    <img src="https://github.com/yuna0x0/ink-luau/raw/main/assets/branding/ink-luau-full-logo-light.svg" alt="ink-luau" width="480">
  </picture>
</h1>

A community-made port of [ink](https://github.com/inkle/ink), inkle's narrative scripting language, to Luau. It runs in Roblox and in standalone Luau runtimes such as Lune and the Luau CLI.

Compile ink source directly in Luau, load story JSON from inklecate or Inky, write and play stories in the Studio plugin, or run them in a multiplayer Roblox game with saves and a dialogue UI.

**[Documentation](https://ink-luau.yuna0x0.com)**&emsp;**[Playground](https://ink-luau.yuna0x0.com/playground/)**&emsp;**[Roblox Creator Store][store]**&emsp;**[Downloads](https://ink-luau.yuna0x0.com/getting-started/installation/)**

[store]: https://create.roblox.com/store/asset/105686613314193

![The ink editor in Roblox Studio, with a story on the left and its preview on the right](https://github.com/yuna0x0/ink-luau/raw/main/site/src/assets/screenshots/editor.webp)

Ported version: ink 1.2.1 plus one commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)). Story format 21 (18 and later can be loaded), save format 10.

## Use

For the compiler and runtime, copy `modules/ink/src` into your project as `ink`. In Roblox, put [ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm) in `ReplicatedStorage` or build it with `rojo build default.project.json -o ink.rbxm`.

| Package manager | Install the compiler and runtime |
| --- | --- |
| [Wally](https://wally.run/package/yuna0x0/ink) | Add `ink = "yuna0x0/ink@0.2.2"` under `[dependencies]` and run `wally install` |
| [pesde](https://pesde.dev/packages/yuna0x0/ink) | Run `pesde add yuna0x0/ink` in a Luau or Roblox project, then `pesde install` |
| [npm](https://www.npmjs.com/package/@rbxts/ink) | Run `npm install @rbxts/ink` in your [roblox-ts](#roblox-ts) project |

For multiplayer dialogue, install [InkRoblox](#roblox-games). It includes ink. For a working NPC in Studio, use the [dialogue starter](#roblox-studio-plugin).

### [API reference](https://ink-luau.yuna0x0.com/reference/overview/)

| Use | For |
| --- | --- |
| [ink](https://ink-luau.yuna0x0.com/reference/ink/) | Compile and play stories in Luau or Roblox |
| [InkRoblox](https://ink-luau.yuna0x0.com/roblox/games/) | Run multiplayer dialogue on the server and display it on the client |
| [InkDebugger](https://ink-luau.yuna0x0.com/reference/ink-debugger/) | Inspect and edit variables in Studio playtests |
| [Studio plugin](https://ink-luau.yuna0x0.com/reference/studio-plugin/) | Find saved projects from an Explorer selection and assign editor shortcuts |
| [roblox-ts](https://ink-luau.yuna0x0.com/reference/roblox-ts/) | Use ink, InkRoblox and InkDebugger from TypeScript |
| [Lune](https://ink-luau.yuna0x0.com/guides/command-line/) | Compile files and export translations from the command line |

See [format checks](https://ink-luau.yuna0x0.com/reference/compatibility/), [project inspection](https://ink-luau.yuna0x0.com/reference/stories/) and [turn checks](https://ink-luau.yuna0x0.com/reference/client/#canchoose).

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

In a Lune project, install the [command line tools](https://ink-luau.yuna0x0.com/guides/command-line/) with pesde.

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json ferry.ink
ink-luau strings story.json strings.csv
```

From a repository checkout, use Lune directly.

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

1. Download [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.4/InkStudio.rbxm) or run `rojo build plugin.project.json -o InkStudio.rbxm` from the repository root.
2. Copy `InkStudio.rbxm` to Studio's local Plugins folder and restart Studio.

Open **Plugins > ink** and choose **New project** or **Open example**. You can write, preview and save stories with **Script Injection** denied.

### Talk to your first NPC

If you use your own scripts, go straight to **Project > Libraries**.

1. Choose **Set up NPC dialogue…** on the welcome screen. If you already have a project, use **Project > Dialogue starter**. Select **Install starter** and allow **Script Injection** to install the game scripts.
2. The starter adds a new Noob and keeps any existing characters. Press **Play**, walk up to the new Noob and choose **Talk**.
3. Stop the test, edit `main.ink` and choose **Save project to place**. Save the place in Studio.

If Studio blocks the scripts, open **Plugins > Manage Plugins** and enable **Script Injection** for **ink-luau**. Choose **Retry** in ink, or cancel to keep editing. Installing, updating and restoring libraries also uses this permission.

If **Install starter** is disabled, check the reason in the dialog. For a version mismatch, open **Project > Libraries**, choose **Update** next to InkRoblox and confirm.

The `Hello` project contains Noob’s lines and choices. To find Noob or replay the optional **Quick tour**, choose **Project > Dialogue starter**. **Select in Explorer** selects the character so you can move it.

Choose **Project > Dialogue starter > Remove starter** to review what will be removed. Projects, libraries and the platform stay in the place. Studio’s Undo restores the starter.

[![Add a character, a Hello story and the dialogue UI in Studio](https://github.com/yuna0x0/ink-luau/raw/main/site/src/assets/screenshots/editor-starter.webp)](https://ink-luau.yuna0x0.com/roblox/studio-plugin/#talk-to-your-first-npc)

### Connect a second NPC

- **Shared progress**. Use two knots in one project. The Captain and Clerk in The Last Ferry share the same ticket.
- **Separate progress**. Save another project and choose **Project > Dialogue starter > Linked stories > Link project**. Select an existing prompt or add a Noob.

A project compiles its main file and any `INCLUDE` files into one story. A [group](https://ink-luau.yuna0x0.com/reference/server/#servergroup) runs independent stories together. Each can declare its own `VAR reply`.

**Unlink** disconnects a project and keeps its files, NPC and prompt. You can unlink `Main` or any other story while one working link remains. Other story IDs stay the same.

**Remove starter** disconnects all stories in one step, even if none can run. Expand **Stories and scripts** to review the linked projects and the two scripts that will be removed. All projects, characters and libraries stay in the place. Talk buttons may still appear without starting dialogue. Check whether other scripts use them before removing them.

### Inspect variables in Studio

The starter connects [InkDebugger](https://ink-luau.yuna0x0.com/reference/ink-debugger/) automatically. For your own game, install **InkDebugger** from **Project > Libraries** and call `InkDebugger.attach(server)` after `Server.new` in a server script.

1. Press **Play** and switch to **Server**. Open **ServerScriptService > InkDebugger > Debug** in Explorer.
2. Open your player’s folder, select `reply` and change its **Value** before choosing **Hi!**
3. To show a panel during the next test, stop Play and choose **Project > Libraries > InkDebugger > Settings**. Choose **View** or **Edit**.

For a group, call `InkDebugger.attachGroup(group)` in your own server script. In Explorer, open the story ID first, then your player. The panel follows the conversation. The starter resets a finished story for replay.

The debugger stays off on live servers and when InkRoblox uses a story store.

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

For an [older project](https://ink-luau.yuna0x0.com/roblox/studio-plugin/#save-and-recover-a-project), back up your place and choose **Update and open** when prompted. Custom scripts that read source files should use `file.Value` in place of `file.Text.Value`.

In **Project > Open project**, use the pencil to rename a saved project or the trash can to delete it. Check any scripts that use the folder name.

If a starter link blocks deletion, choose **Linked stories** to unlink the project. When no other story works, link another working project or choose **Remove starter**. Then return to the list and delete the project. Undo restores the project and the starter in separate steps.

Studio’s Undo and Redo update the open project. If a change conflicts with unsaved edits, ink keeps your files open as a draft.

Studio can close without warning about unsaved edits in ink. To [recover a draft](https://ink-luau.yuna0x0.com/roblox/studio-plugin/#save-and-recover-a-project), check **Project > Local drafts** on the same device.

If the name matches a saved project, choose **Save as…** to keep both. **Overwrite** removes files missing from the draft.

<details>
<summary>Load a story with the standalone ink module</summary>

Install `ink` in `ReplicatedStorage`. In a server script, replace `Ferry` with your project name and `InkStories` with your folder name if you changed it. The loop joins the numbered parts of large stories.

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

<details>
<summary>Rename the InkStories folder</summary>

New folders have the boolean attribute `InkStoriesRoot` set to `true`. For an older place, add it before renaming `InkStories`. Keep one project folder directly under `ServerStorage`. Use `Stories.root()` in your own InkRoblox scripts.

</details>

### Manage libraries

Open **Project > Libraries** to see each library’s version and location.

- **Update** appears for verified older copies. Check the path and both versions before confirming. InkStudio installs its bundled build.
- Updating InkRoblox also updates its bundled ink. InkDebugger updates separately.
- Only update a manual copy if you want InkStudio to manage it.
- Use the trash icon to [remove an unchanged library managed by InkStudio](https://ink-luau.yuna0x0.com/roblox/studio-plugin/#libraries). The dialogue starter needs InkRoblox. Dialogue still works after you remove InkDebugger.
- For Wally, pesde, npm or a linked Roblox package, use your package manager.
- For a [custom build](https://ink-luau.yuna0x0.com/roblox/studio-plugin/#libraries), set `InkCustom` to `true` on the library before editing.

## Roblox games

InkRoblox runs a story for each player on the server. The client displays the current turn and sends back a choice.

- **Studio**. Put [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm) in `ReplicatedStorage` and use the model examples below.
- **Wally**. Add `InkRoblox = "yuna0x0/ink-roblox@0.2.2"` under `[dependencies]` and run `wally install`.
- **pesde**. For a new Rojo project, run `pesde init` and choose `roblox` and `pesde/scripts_rojo`. Run `pesde add yuna0x0/ink_roblox --alias InkRoblox`, then `pesde install`.
- **roblox-ts**. Use the [npm setup](#roblox-ts).

<details>
<summary>Using packages in your own game</summary>

Map shared packages to `ReplicatedStorage.Packages`. Wally and pesde expose the modules as fields. Use these imports in place of the model imports below.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

Keep InkDebugger on the server. Put [InkDebugger.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkDebugger.rbxm) in `ServerScriptService` for a manual installation. Use `[server-dependencies]` in Wally or `roblox_server` in pesde. The [installation guide](https://ink-luau.yuna0x0.com/getting-started/installation/) shows the paths and how to enable the panel.

</details>

Use [Interaction](https://ink-luau.yuna0x0.com/reference/interaction/) to start a conversation from a proximity prompt.

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- A project saved by the Studio plugin, or any compiled story as JSON
	story = Stories.read(assert(Stories.root()).Ferry),
	-- Optional: keeps the story of each player
	store = game:GetService("DataStoreService"):GetDataStore("Stories"),
})

-- Starts at the knot `captain`
local Interaction = require(InkRoblox.Interaction)
local prompt = workspace.Captain:FindFirstChildWhichIsA("ProximityPrompt", true)
Interaction.bind(server, assert(prompt), "captain", 12)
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

### Keep progress between visits

Pass a `store` to `Server.new` or `Server.group` to [save progress](https://ink-luau.yuna0x0.com/roblox/games/#saves). The starter runs without one.

Moving existing saves into a [group](https://ink-luau.yuna0x0.com/reference/server/#servergroup)? Back them up first. Set `legacyStory` to the ID of the original story. Older servers cannot read converted saves.

Walking away or dying closes the dialogue. If the player disconnects mid-turn, the server saves the last completed turn. Store rewards with the story or prevent duplicate grants in your inventory.

Reset stays enabled by default. To disable it during dialogue, turn on `DisableResetDuringDialogue` under **StarterPlayer > StarterPlayerScripts > InkDialogue**. Leave it off if your game handles Reset.

### Try the ferry example

Play [The Last Ferry on Roblox](https://www.roblox.com/games/94600732641238) or open [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl) in Studio and press **Play**. To build it from source, run `rojo build example.project.json -o Ferry.rbxl`. The server builds the pier when the game starts.

To edit [`ferry.ink`](https://github.com/yuna0x0/ink-luau/blob/main/example/ferry.ink) in Studio, open **Project > Open project > Ferry**. For the original v0.1.0 place, choose **Project > The Last Ferry > Convert project** first.

Talk to the captain, buy a ticket from the clerk for three coins, then talk to the captain again. The ticket in your backpack unlocks a new reply. The ticket and balance are saved with the story. Each completed trip starts the next one with five coins. Studio keeps progress for the current playtest only.

The **Talk** prompt, speaker names, dialogue and choices follow the player's language. The place includes [translations in all 15 editor languages](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv), with English as the fallback. To try another language in Studio, set **Test > Player Emulator > Enable Test Profile** and choose a locale before pressing **Play**.

## roblox-ts

Starting with 0.2.2, the roblox-ts packages use the `@rbxts` scope. The compiler and runtime move from `@yuna0x0/ink-luau` to `@rbxts/ink`. Existing projects keep their original names until you [update the dependencies, imports and Rojo paths together](https://ink-luau.yuna0x0.com/roblox/roblox-ts/#migration).

Install only the [compiler and runtime](https://www.npmjs.com/package/@rbxts/ink) with `npm install @rbxts/ink`. For multiplayer dialogue, install the matching versions together.

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Keep `node_modules/@rbxts` in `compilerOptions.typeRoots`. Map shared packages individually in Rojo.

For the optional Studio debugger, install `@rbxts/ink-debugger` and map it only under `ServerScriptService`. Mapping the entire `@rbxts` folder into `ReplicatedStorage` would also send the debugger to clients. See the [roblox-ts guide](https://ink-luau.yuna0x0.com/roblox/roblox-ts/) and [example Rojo project](tests/roblox-ts/default.project.json).

```ts
import ink from "@rbxts/ink";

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

For package checks, use Python 3.11+, Node.js 26, npm 11.15+ and the pnpm version in `package.json`.

- Run `python3 tools/check-packages.py` to build and check the Wally, pesde and npm archives. It prints the output folder.
- For the roblox-ts example, run `pnpm install --frozen-lockfile --ignore-scripts` and `pnpm test:roblox-ts`. The test installs the packed modules in a separate project. Open `build/ink-roblox-ts.rbxl` in Studio and press **Run**.

See [Contributing](CONTRIBUTING.md) for component versions and checks.

## License

MIT. See `LICENSE` and `THIRD-PARTY-NOTICES.md`.

This is a community-made port of ink, not affiliated with or endorsed by inkle, Roblox or the Luau team. Luau is a trademark of Roblox Corporation.
