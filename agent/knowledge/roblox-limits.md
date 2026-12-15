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
