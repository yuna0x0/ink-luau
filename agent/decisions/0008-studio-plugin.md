# 0008: Studio authoring plugin

Date: 2026-12-16. For the owner's review.

The [editor revision](0013-editor.md) supersedes the original file list, startup and draft behavior below.

## Editor

Build `plugin.project.json` separately from the library. It bundles the same `src/` compiler and runtime with a Studio toolbar and dock widget. `plugin/core/` uses only the Luau standard library. The rest of `plugin/` uses Studio APIs.

The editor overlays a multiline text box with escaped rich text and line markers for the visible rows. The scanner reuses unchanged rows if their incoming block comment state matches. It collects names across the open files and offers completions in context. This is a lexical approximation. It does not resolve scope or validate a declaration. See the [tree-sitter comparison](../research/2026-12-16-tree-sitter-in-luau.md).

After 280 ms without a change the compiler checks the whole project. It supplies file and line diagnostics. An edit invalidates pending work and the previous compiled output. Save compiles immediately if necessary.

## Language

All texts are in `plugin/core/languages/`, one file per language, with `en.luau` as the reference. `core/Language.luau` picks the file for `StudioService.StudioLocaleId` when the plugin starts. A missing language falls back to English. The tests compare the keys and the `{values}` of every file with English.

- The languages are the ones that the plugins bundled with Studio 0.751 cover in full (2026-12-16). They cover Hindi and Dutch only in part, so those show English here.
- The translations were written with the project, not by professional translators. Common terms follow the wording of Studio's own plugins.
- In English: compiler and runtime messages of ink, the terms knot, stitch and divert, names in the Explorer and the example story.
- Buttons are as wide as their text (`UI.fit`), and a row gives the space that is left to one control (`UI.fill`). All languages fit at 640×360. A new text needs a check at that size: German and Indonesian have the least space left in the preview bar.

To add a language, copy `en.luau`, translate it and add it to `Language.all`.

## Signals

A current Baseplate uses deferred signals, an older place can use immediate ones, and the plugin runs in both. Compare values instead of setting a flag around a change: the event can arrive after the flag is reset. `CodeView` keeps the text it knows for this reason, and closes the suggestions 0.2 seconds after the text box loses focus, so that a click on a suggestion still arrives.

## Theme and logo

- Surfaces, controls and the accent use `settings().Studio.Theme:GetColor()`. `plugin/Theme.luau` maps role names to Studio colors. `plugin/core/Palette.luau` supplies the remaining text and syntax colors for light and dark. The tests require a contrast of 4.5:1 for these against the editor, current line and panel colors of Studio 0.751.
- Each object stores its role names as attributes. `ThemeChanged` recolors the existing objects, so the draft, caret, open file and preview stay as they are. Highlighted rows store syntax roles and take their colors when painted.
- The theme counts as dark when `MainBackground` is dark. The logo for dark backgrounds is used then.
- `plugin/core/LogoData.luau` holds the square mark without its background as 64×64 pixels. `node tools/logo.mjs` generates it from `assets/branding` with rsvg-convert and ImageMagick. The header draws it through an `EditableImage` and shows the text "ink" if that fails.
- The ribbon does not draw an `EditableImage`. `IconContent` accepts it and reads back `Object`, but the default icon stays. Tested with 32 and 64 pixel images, set at once and after 8 seconds, next to a `rbxasset://` icon that was drawn. The button uses uploaded images instead. With the owner's approval `ink-luau-icon-dark.svg` and `ink-luau-icon-light.svg` were uploaded to their Roblox account as 128 pixel PNGs:

  | Theme | Decal | Image, used by `Main.server.luau` |
  | --- | --- | --- |
  | Dark | 134474471668907 | 120091394388067 |
  | Light | 112081984464462 | 109737400525900 |
- Do not set `Studio.Theme` from a plugin script. In Studio 0.751 on macOS this ended the process with `UIContext::requireUIContext not on UI thread`.

## Project format

- Import reads only the selected files. Open accepts a saved project or selected source `StringValue` instances. Include paths resolve by filename within that selection. Reject duplicates and invalid UTF-8. Normalize newlines and remove a leading UTF-8 BOM.
- [0039](0039-text-sources.md) supersedes the following source storage and double-click rules in InkStudio 0.4.0.
- Save writes a folder under `ServerStorage.InkStories` with `InkProject = true` and `InkMain` set to the entry filename. `Sources` contains one `ModuleScript` per file. It holds no code, only a comment, and the text is in its child `StringValue` `Text`. If Studio does not let the plugin add scripts, the file is a `Folder` instead, until a later save can replace it. Projects from before 2026-12-16 have a `StringValue` per file. They open as before, and saving converts them. `Compiled` is a `StringValue` containing ink JSON. For any value beyond 180,000 bytes, continue in child values named `2`, `3` and so on, splitting only between UTF-8 characters.
- Save requires a successful compile. Compare the stored entry, files and JSON with the opened revision before updating. Preserve the folder, existing values and other project children. Group the writes into one Studio undo step. Reopen after undo or an outside change.
- While the editor is open, it shows the ink file that is selected in the Explorer. It loads another project only without unsaved changes. The toolbar button and the plugin action open the editor at the selected file. A double-click opens the file as a script: the plugin closes that document and shows the file in the editor, and asks before it discards changes.
- An ink file can have the logo or react to a double-click, see [Roblox limits](../knowledge/roblox-limits.md#explorer). The owner chose the double-click on 2026-12-16. The project folder has the logo.
- The tabs are the open files. `×` only closes a tab. The owner asked for this on 2026-12-16: a first version removed the file from the project, which is not what a code editor does. The list before the tabs shows all files of the project and has Rename and Delete. Delete asks first, and the main file has no Delete.
- Adding, renaming and deleting a file also changes the `INCLUDE` lines (`plugin/core/Project.luau`). Saving removes the sources of deleted files from the place.
- A button that confirms a loss, such as Delete or Discard, is red (`danger` in `Palette.luau`), requested by the owner.
- Drafts live in the widget until the plugin unloads. Save the project and then the place to keep them. The plugin does not write to disk or update the source instances it imported.

## Preview

Run the compiled story locally. Bind no game functions. Allow ink fallbacks. Use `ContinueAsync(3)` in a loop with a five millisecond budget per heartbeat. Stop after 500 transcript entries or 300 advances without a choice. These bounds apply to playback. Compilation is synchronous.

Back, Restart and live edits recompile from the beginning. Replay previous choices as long as their index and text still match. Random outcomes can change. State shows the current turn, flow, path, choice count and globals. Player saves and networked playback are in the Roblox layer, see [0009](0009-roblox-layer.md).

Within a playthrough, dialogue and tags are append-only. A choice starts one bounded playback step immediately. If more steps are needed, keep the existing transcript visible and disable the old choices until playback is ready. Retain the existing line labels and replace only the choices and notices. Rebuild the transcript when the session or view changes. Allow for the width of Back before the first choice so its appearance keeps the toolbar height stable.

### Preview tags

Follow the [playground](../../site/src/components/Playground.astro) for dialogue and available choices. Each Ink tag has its own outlined label after the text. Keep the tags on a chosen reply in the transcript. A tag on a choice belongs to the same button, so clicking it selects the reply. Render story text and tags as plain text.

Use a [wrapping layout](https://create.roblox.com/docs/ui/list-flex-layouts#wrapping) so a tag moves to the next line as a unit. A tag wider than the panel can wrap inside its border. Studio reports the widest line of a paragraph. Measure the final line separately to use the space after it. Check word boundaries first, then grapheme boundaries for text that wraps without spaces. Repeat the measurement only if the width or text size changes.
