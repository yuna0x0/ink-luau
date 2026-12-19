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
- Studio opens a native tab before `ScriptEditorService.TextDocumentDidOpen`. InkStudio 0.4.0 leaves those tabs alone. See [Opening from Explorer](../decisions/0015-editor-projects.md#opening-from-explorer).
- Studio sessions differed in how Luau treated bytes above 127 in `%c` and `%s`. In one session, `%c` matched a byte of `中` and `%s` matched the last byte of `你`. Trim ASCII whitespace explicitly and check control characters by Unicode code point in project and source names.
- `ChangeHistoryService:GetCanRedo()` is false in the command bar after an undo from the command bar, also for an ordinary part.

## Change signals

Tested from a script in Studio 0.751 on 19 December 2026:

- `DescendantAdded` on a service fires for every object of an inserted tree. A move between two parents inside the same service fires neither `DescendantAdded` nor `DescendantRemoving` on that service.
- `DataModel.ItemChanged` reported `Parent` and `Name` changes. It did not fire for `SetAttribute`. Follow attributes with `AttributeChanged` on the object itself.
- `ChangeHistoryService.OnRecordingStarted` and `OnRecordingFinished` fire for recordings started by other plugins, with the recording name.
- Changes made outside a recording become part of the next waypoint. Undo of that recording reverts them as well. Commit a fixture recording first when a test must undo one step only.
- An object restored by Undo is the same instance. Listeners connected before the deletion still fire.
- A tool that wraps a script in its own recording makes `TryBeginRecording` return nil for as long as that script runs, including while it waits. Start the work from `task.delay` and read the result in a later call.
- `PluginManager():CreatePlugin()` returns a plugin object that can create a dock widget. The editor modules can be mounted in it from a test place without installing a plugin.
- Studio counts the `HttpService` requests of all installed plugins against one limit. A plugin that fails about 300 requests a second to a closed local port makes every other plugin fail with "Number of requests exceeded limit", the Rojo plugin among them. The Studio log lists the failed requests with their address. Switch the plugin off in **Manage Plugins**.
- The Studio input tools deliver the text of a key and the key press in either order. `FocusLost` of a `TextBox` fired 3 ms before the carriage return of the same Return key arrived in one run. Code that handles both must accept either order.
- Studio loads a local plugin file when a place opens. A replaced file in the local Plugins folder takes effect after the place is closed and opened again.
- Drafts of local places (PlaceId 0) are shared by all local places on the device.

## Language of Studio

- `StudioService.StudioLocaleId` has the form `en_US` and is [documented for plugins](https://create.roblox.com/docs/reference/engine/classes/StudioService). The documentation does not list the languages, or say whether the value changes while Studio runs.
- Scripts cannot read `Workspace.SignalBehavior`. Fire a `BindableEvent` and check whether its handler has run to find out the mode.
- A click sent to Studio in the background takes the focus from a plugin's `TextBox` after about 40 ms.

## Games and tests

- [Scriptable cameras](https://create.roblox.com/docs/workspace/camera) need a Focus update every frame. The speaker shot stays bound just after the default camera until the return is complete. On 17 December, a scripted prompt test changed CameraType back to Custom before the old approach tween finished. Normal keyboard activation kept Scriptable. Do not infer a particular cause from a single Studio test.
- [Automatic text capture](https://create.roblox.com/docs/production/localization/automatic-translations) applies to eligible UI. The ferry client translates its tagged prompts and dialogue from the same table. Both have automatic localization disabled. The speaker tag and the prompt name stay in English for character lookup. Refresh the prompts on [translator locale changes](https://create.roblox.com/docs/production/localization/localize-with-scripting#react-to-users-switching-languages).

- In a local Studio place, `GetTranslatorForPlayerAsync` reported that publication was required. The older player translator used English even with a Traditional Chinese test profile. [Player Emulator](https://create.roblox.com/docs/studio/testing-modes#player-emulation) set `LocalizationService.RobloxLocaleId` to `zh-tw` and left `Player.LocaleId` at `en-us`. See the [Studio issue](https://devforum.roblox.com/t/player-emulator-does-not-change-playerlocaleid/4915075).
- In Studio use the emulator locale. With one local table and no game ID, [LocalizationTable:GetTranslator](https://create.roblox.com/docs/reference/engine/classes/LocalizationTable#GetTranslator) returned immediately. The service call for the same locale took 10 seconds. For multiple tables or a published place use Roblox’s service to resolve priorities. Live games use [GetTranslatorForPlayerAsync](https://create.roblox.com/docs/reference/engine/classes/LocalizationService#GetTranslatorForPlayerAsync).
- `StudioTestService:ExecuteMultiplayerTestAsync` starts a server and clients from a plugin. `EndTest` on the server returns a value to it.
- `StudioDeviceSimulatorService` changes the simulated device from the command bar, also during a test. Studio keeps the device after a restart.
- A `ScrollingFrame` with `ScrollBarThickness` 0 still draws a thin line if its content is as high as the frame. `ScrollBarImageTransparency` hides it.
- Scripts in `StarterPlayerScripts` can start before the modules next to them are copied. Use `WaitForChild`.
- With `Workspace.PlayerScriptsUseInputActionSystem` enabled, as in a new Baseplate, the player scripts are in `StarterPlayer.PlayerModule` instead of `PlayerScripts`, and `GetControls` does not exist. `InputContexts.CharacterContext.Enabled` turns walking and jumping off. Without the setting, `PlayerModule:GetControls()` is the way.
- With deferred signals, a `RemoteFunction` callback can run before the handler of a `RemoteEvent` that was fired earlier.
