# Roblox limits

From the Roblox Creator documentation and local Studio tests on 2026-12-16.

- [StringValue](https://create.roblox.com/docs/reference/engine/classes/StringValue) holds at most 200,000 characters. The plugin keeps each part at or below 180,000 bytes. A 189,020-byte source saved as two parts and reopened exactly.
- `ScriptEditorService:RegisterAutocompleteCallback` and `RegisterScriptAnalysisCallback` let a plugin supply completions and diagnostics with line and character ranges. The callbacks should not yield.
- No API for custom syntax highlighting was found in `ScriptEditorService`, `ScriptDocument` or `Plugin`.
- [StudioService:PromptImportFilesAsync](https://create.roblox.com/docs/reference/engine/classes/StudioService#PromptImportFilesAsync) with `{ "ink" }` opened the native picker. The returned `File` objects exposed the names including `.ink` and the contents through `GetBinaryContents()`. Selecting two files resolved an include in the plugin.
- [Studio widgets](https://create.roblox.com/docs/studio/build-studio-widgets) support a docked or floating editor. [TextBox.CursorPosition](https://create.roblox.com/docs/reference/engine/classes/TextBox#CursorPosition) uses one-based byte positions. A completion and a diagnostic jump both moved the caret in the plugin.
- [ChangeHistoryService](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService) grouped source and compiled output in a single undo step. The editor rejected a save after undo changed the stored revision.
- Script Sync is documented for Luau scripts. Rojo's `syncRules` can map a pattern such as `*.ink` to a text instance.

The plugin stores source in data instances. It does not need a Luau wrapper or a script analysis callback. See [0008](../decisions/0008-studio-plugin.md).

## Explorer

Tested with a local plugin in Studio 0.751:

- `Folder` and `Model` have `ExplorerIconContent`, which draws an uploaded image. `StringValue` and `ModuleScript` have no such property.
- A double-click on a `Folder` or a `StringValue` gives a plugin only the `Selection.SelectionChanged` of the first click.
- A double-click on a `ModuleScript` fires `ScriptEditorService.TextDocumentDidOpen`, and a plugin can close that document again. So an item can have the logo or react to a double-click, but not both.
- `ChangeHistoryService:GetCanRedo()` is false in the command bar after an undo from the command bar, also for an ordinary part.

## Language of Studio

- `StudioService.StudioLocaleId` has the form `en_US` and is [documented for plugins](https://create.roblox.com/docs/reference/engine/classes/StudioService). The documentation does not list the languages, or say whether the value changes while Studio runs.
- Scripts cannot read `Workspace.SignalBehavior`. Fire a `BindableEvent` and check whether its handler has run to find out the mode.
- A click sent to Studio in the background takes the focus from a plugin's `TextBox` after about 40 ms.

## Games and tests

- `LocalizationService:GetTranslatorForPlayerAsync` fails in a place that is not published. The deprecated `GetTranslatorForPlayer` works there.
- `StudioTestService:ExecuteMultiplayerTestAsync` starts a server and clients from a plugin. `EndTest` on the server returns a value to it.
- `StudioDeviceSimulatorService` changes the simulated device from the command bar, also during a test. Studio keeps the device after a restart.
- A `ScrollingFrame` with `ScrollBarThickness` 0 still draws a thin line if its content is as high as the frame. `ScrollBarImageTransparency` hides it.
- Scripts in `StarterPlayerScripts` can start before the modules next to them are copied. Use `WaitForChild`.
- With `Workspace.PlayerScriptsUseInputActionSystem` enabled, as in a new Baseplate, the player scripts are in `StarterPlayer.PlayerModule` instead of `PlayerScripts`, and `GetControls` does not exist. `InputContexts.CharacterContext.Enabled` turns walking and jumping off. Without the setting, `PlayerModule:GetControls()` is the way.
- With deferred signals, a `RemoteFunction` callback can run before the handler of a `RemoteEvent` that was fired earlier.
