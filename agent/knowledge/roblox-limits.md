# Roblox limits

From the `Roblox/creator-docs` repository, read on 2026-12-16. Nothing here has been tried in Studio.

- `StringValue.Value` holds at most 200,000 characters. Larger stories need splitting.
- `ScriptEditorService:RegisterAutocompleteCallback` and `RegisterScriptAnalysisCallback` let a plugin supply completions and diagnostics with line and character ranges. The callbacks should not yield.
- No API for custom syntax highlighting was found in `ScriptEditorService`, `ScriptDocument` or `Plugin`.
- `StudioService:PromptImportFileAsync` and `PromptImportFilesAsync` import files and accept an extension filter.
- Script Sync is documented for Luau scripts. Rojo's `syncRules` can map a pattern such as `*.ink` to a text instance.

Open question: what Studio's own Luau analysis reports when ink text is stored in a `ModuleScript`. Wrapping it in a long string is one option to test.
