# 0008: Studio authoring plugin

Date: 2026-12-16. For the owner's review.

## Editor

Build `plugin.project.json` separately from the library. It bundles the same `src/` compiler and runtime with a Studio toolbar and dock widget. `plugin/core/` uses only the Luau standard library. The rest of `plugin/` uses Studio APIs.

The editor overlays a multiline text box with escaped rich text and line markers for the visible rows. The scanner reuses unchanged rows if their incoming block comment state matches. It collects names across the open files and offers completions in context. This is a lexical approximation. It does not resolve scope or validate a declaration. See the [tree-sitter comparison](../research/2026-12-16-tree-sitter-in-luau.md).

After 280 ms without a change the compiler checks the whole project. It supplies file and line diagnostics. An edit invalidates pending work and the previous compiled output. Save compiles immediately if necessary.

## Project format

- Import reads only the selected files. Open accepts a saved project or selected source `StringValue` instances. Include paths resolve by filename within that selection. Reject duplicates and invalid UTF-8. Normalize newlines and remove a leading UTF-8 BOM.
- Save writes a folder under `ServerStorage.InkStories` with `InkProject = true` and `InkMain` set to the entry filename. `Sources` contains one `StringValue` per file. `Compiled` is a `StringValue` containing ink JSON. For any value beyond 180,000 bytes, continue in child values named `2`, `3` and so on, splitting only between UTF-8 characters.
- Save requires a successful compile. Compare the stored entry, files and JSON with the opened revision before updating. Preserve the folder, existing values and other project children. Group the writes into one Studio undo step. Reopen after undo or an outside change.
- Drafts live in the widget until the plugin unloads. Save the project and then the place to keep them. The plugin does not write to disk or update the source instances it imported.

## Preview

Run the compiled story locally. Bind no game functions. Allow ink fallbacks. Use `ContinueAsync(3)` in a loop with a five millisecond budget per heartbeat. Stop after 500 transcript entries or 300 advances without a choice. These bounds apply to playback. Compilation is synchronous.

Back, Restart and live edits recompile from the beginning. Replay previous choices as long as their index and text still match. Random outcomes can change. State shows the current turn, flow, path, choice count and globals. Player saves and networked playback belong to stage 5.
