# 0047. Find and Replace commands

InkStudio 0.5.0, 19 December 2026. Revises the keyboard and selection rules in [0014](0014-editor-commands.md#find-and-replace) and [0046](0046-line-breaks.md). The toolbar toggle and Escape behaviour in [0045](0045-search-toggle.md) remain.

## Editor behaviour

The [macOS keymap](https://github.com/zed-industries/zed/blob/main/assets/keymaps/default-macos.json#L444-L488) and [Windows keymap](https://github.com/zed-industries/zed/blob/main/assets/keymaps/default-windows.json#L409-L446) in Zed distinguish the query editor from the replacement editor. The [search defaults](https://github.com/zed-industries/zed/blob/main/assets/settings/default.json#L822-L855) enable wrapping and populating a new query from the cursor. [Visual Studio Code](https://code.visualstudio.com/docs/editing/codebasics#_find-and-replace) also documents selection scope, multiline paste and Ctrl+Enter in both fields. These are interaction references. No source code or assets were imported.

| Input | Find | Replace |
| --- | --- | --- |
| Enter | Next match, wrapping at the end | Replace one and advance |
| Shift+Enter | Previous match, wrapping at the start | Insert a line break |
| Ctrl+Enter | Insert a line break | Insert a line break |
| Alt+Enter or Command+Return | Insert a line break | Insert a line break |
| Escape | Close the bar and focus the source | Close the bar and focus the source |

Keep the existing alternate line break keys on macOS. In Zed, Alt+Enter selects multiple matches and the replacement editor binds Replace All to Command+Enter on macOS and Ctrl+Enter on Windows. InkStudio has a single source selection. It uses the **All** button for Replace All and reserves modified Enter for editing the fields, with Shift+Enter in Find as the navigation exception.

Opening Find takes the selection, including line breaks, or the ink identifier at the cursor. The first match starts at that word even if the cursor is in the middle. A repeated Find keeps the replacement row open. The previous and next commands reuse the query after Escape. Both are in Edit and available as Studio actions, as is Find in Selection. A field menu offers Insert line break and the last 20 distinct nonempty entries up to 4096 bytes each. The two histories are separate, kept in memory and cleared on project reset.

**Find in selection** captures a half-open byte range before navigating. The search begins at its first byte and accepts only matches wholly inside the range. Whole-word checks still inspect the neighbouring source bytes. Replacements, including deletion, and undo adjust the end of the range. If edits change the surrounding text, close the scoped search so a later Replace All cannot silently widen to the file. The × on the scope row explicitly returns to the whole file. A tab switch closes the bar.

Matching remains literal in the active source. Case-insensitive matching folds ASCII. The plugin retains its whole-word and grapheme checks. Regex, multiple cursors and project-wide replacement are outside this change.

## Studio input

[Studio widgets](https://create.roblox.com/docs/studio/build-studio-widgets) have their own input handling. Both fields use a single-line native TextBox with a growing multiline display. Read the modifiers from the [input object](https://create.roblox.com/docs/reference/engine/classes/InputObject#IsModifierKeyDown) on [FocusLost](https://create.roblox.com/docs/reference/engine/classes/TextBox#FocusLost). Studio can consume other keys before the plugin receives InputBegan. The arrow keys for history, Tab to the source and shortcuts such as F3 depend on delivery. The buttons, menus and bindable Studio commands remain available.

A carriage return delivered before plain Enter used to take precedence over the key. A character after plain Enter could remain in the field. SearchField now uses the key for the command and pairs a single CR, LF or CRLF in either order for every Enter action. SearchBox delays navigation for a possible paired character, reads any pending edit before the command and restores the field selection on focus. A modified key inserts one break even when Studio sends both events. An unrelated edit or blur ends the pair. A single pasted newline and a separate Enter within 0.25 seconds can still look like one press.

If Studio reports Control+Return as an unmodified Return, the two inputs are indistinguishable to the plugin. The field menu inserts a line break at the caret or over the selection without relying on that report.

## Checks

In Studio 0.751 on macOS with deferred signals, Studio input reported Ctrl for both Control keys. A separate carriage return immediately before Enter and then after Enter advanced the same one-line query twice, retaining the caret. Shift+Enter moved back. Ctrl+Enter inserted one break. In Replace, Ctrl+Enter and Shift+Enter each inserted one break. Plain Enter with a carriage return replaced one match, retained focus and advanced. One undo restored the source.

Find in Selection and Replace All changed two selected matches and left a third outside. One undo restored the file and its scoped count. Clearing scope restored three matches. Also checked a backward multiline selection, the initial word, recent entries in both menus, insertion from a menu, Escape and wrap in both directions. All 879 shared tests passed in Studio, Lune and the Luau CLI.

The owner confirmed Shift+Enter on the previous build. The current checks used Studio input in an isolated widget. Physical Control+Return, OS clipboard events, Windows and translated layouts remain unverified.
