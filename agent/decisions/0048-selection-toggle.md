# 0048. Find in selection toggle

InkStudio 0.5.1, 20 December 2026. This replaces the additional scope row and its close control in [0047](0047-search-commands.md). The owner requested a control like those in Zed and Visual Studio Code.

[Zed](https://github.com/zed-industries/zed/blob/main/crates/search/src/buffer_search.rs#L270-L299) uses a quote icon and fills the active toggle. [Visual Studio Code](https://code.visualstudio.com/docs/editing/codebasics#_find-in-selection) initially searches the file. Its [Find widget](https://github.com/microsoft/vscode/blob/main/src/vs/editor/contrib/find/browser/findWidget.ts#L1094-L1128) puts a toggle before Close. It [keeps that toggle enabled](https://github.com/microsoft/vscode/blob/main/src/vs/editor/contrib/find/browser/findWidget.ts#L515-L528) while scoped, even if the current selection has collapsed.

Place the [Lucide text-quote icon](https://github.com/lucide-icons/lucide/blob/0.468.0/icons/text-quote.svg) between Next match and Close. Use the existing translation for its tooltip. Highlight selected search options with the same fill and accent as the toolbar and retain the outline. Changing the scope keeps the search bar height, query and replacement. The menu, context menu, bindable action and keyboard shortcut use the same toggle.

A nonempty source selection enables the inactive button. Turning it on captures the range before match navigation selects a hit. Keep the active button available even after deleting all matches. Clicking it again searches the whole file. Closing the search clears the scope. The existing rules for edits, undo and file changes still apply.

Keep the field menus for recent entries and the line break fallback described in [0047](0047-search-commands.md#studio-input). These work even when Studio does not deliver the modifier to the text box.
