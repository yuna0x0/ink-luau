# 0014 Studio editor commands and navigation

2026-12-16, reviewed for release preparation on 2026-12-17. This revises the menus, search and clipboard in [0013](0013-editor.md). The reference projects informed interaction choices. The implementation uses Luau and Studio controls. No source or assets were imported from either editor.

See [0015](0015-editor-projects.md) for the current menus, tabs, file handling and recovery.

## Source and file menus

Inky sends [right-clicks](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/contextmenu.js#L4-L6) to [Electron](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/main-process/main.js#L29-L48) for Cut, Copy and Paste. Its [Edit menu](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/main-process/appmenus.js#L241-L272) also has undo, redo and selection. Zed [preserves a selection under the pointer](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/editor/src/mouse_context_menu.rs#L193-L302) and otherwise moves the caret. It offers context actions and uses the [system clipboard](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/editor/src/clipboard.rs#L566-L701). Neither source menu includes a separate Delete command. Zed separates [closing tabs](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/workspace/src/pane.rs#L3154-L3240) from [deleting files](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/project_panel/src/project_panel.rs#L1292-L1301).

Studio's [TextBox](https://create.roblox.com/docs/reference/engine/classes/TextBox) handles system cut, copy and paste. [CopyToClipboard](https://robloxapi.github.io/ref/class/StudioService.html#member-CopyToClipboard) requires RobloxScriptSecurity. A regular plugin has no supported read and write interface for clipboard menu actions. Remove the separate project clipboard and use native keyboard commands. Backspace and Delete still remove selected text without copying it.

Right-click offers Find and Select all, plus Go to definition for a resolved target. Keep line edits and history under Edit. Tabs close individually, together or except for the chosen tab. The file list owns rename and confirmed deletion. Display both icons on hover, with deletion available only for non-main files. Use File for project actions and draft recovery.

## Navigation and panels

Inky provides [Alt-click navigation](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/editorView.js#L47-L73), [scope lookup](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/inkProject.js#L605-L654), a [symbol outline](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/navView.js#L117-L215) and [file and knot controls](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/toolbarView.js#L110-L116). Zed places [panel controls at the ends of the status bar](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/workspace/src/workspace.rs#L2110-L2121). Both bottom corners of the plugin remain available when the panels are hidden, including when the last tab closes.

Build the outline from the current file's scanned rows. Keep knots, stitches and functions in source order, including external declarations. Alt-click and Go to definition follow includes, diverts and recognized references across project files. Prefer a local stitch or label to a global name. Skip ambiguous destinations. This is a lexical lookup and can miss references in complex expressions. It works during a compile error.

## Selecting from blank space

The native [TextBox](https://create.roblox.com/docs/reference/engine/classes/TextBox#SelectionStart) spans the code pane. Left padding keeps the text aligned with the gutter. Only numbered rows handle line selection.

Arrow navigation uses extra newlines around the source. A press below the last line maps to the end of the file. In Studio, moving the native cursor before the drag reaches text cancels the selection anchor. Clamp the displayed range immediately. Correct the native range when it contains source text or the mouse is released.

## Find and replace

Inky uses the [Ace search box](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/acesrc/ext-searchbox.js#L250-L291) with a [collapsible replacement row](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/acesrc/ext-searchbox.js#L320-L394). Zed has [buffer search controls](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/search/src/buffer_search.rs#L233-L410), [search defaults](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/assets/settings/default.json#L823-L855) and [replace then advance](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/search/src/buffer_search.rs#L1783-L1835).

Start with the current single-line selection. Show visible matches, the current index and total, previous and next with wrap, match case and whole word. A chevron reveals the localized Replace and All buttons. Draw directional icons with geometry. Treat the query as literal text, fold ASCII case by default and compare other bytes exactly. Whole words use ink identifier boundaries. Replace All uses one edit in the active file.

[Studio widgets](https://create.roblox.com/docs/studio/build-studio-widgets) receive input differently from a game. The macOS Studio test driver moved the native caret but did not deliver the tested Find chord to the source InputBegan handler. Keep the magnifier and Edit entries. Register [bindable actions](https://create.roblox.com/docs/reference/engine/classes/Plugin#CreatePluginAction) for Find and Replace. Leave the choice of shortcut to the user.
