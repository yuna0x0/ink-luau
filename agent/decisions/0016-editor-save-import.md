# 0016 File saves, import and editor feedback

2026-12-17, reviewed for release preparation on 2026-12-17. Extends [0015](0015-editor-projects.md).

## Saving

See [0039](0039-text-sources.md) for the source layout and the update offered when opening an older project. A draft cannot overwrite older files.

[Zed's active item](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/workspace/src/workspace.rs#L4614-L4628) and [Save All](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/workspace/src/workspace.rs#L4011-L4023) have separate scopes. [VS Code lists separate Save and Save All commands](https://code.visualstudio.com/docs/reference/default-keybindings). Studio still owns saving the place.

Keep the primary project action. After the first project save, offer **Save file to place** for a specific file or tab and an assignable active-file action. Do not bind over Studio Save. Apply the selected text to the saved source set. Compile that set with the saved entry point. Write the one source and its build in a single [ChangeHistoryService recording](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService). Preserve the last successful JSON on compilation failure. Reject an external change before writing. Unrelated source objects retain their identity.

A new source can be saved separately. Its INCLUDE in a different file remains a separate edit. Apply renames, deletions and entry changes with the project action. Refresh the saved baseline, edited-file indicators and the entire recovery copy after either save.

## Import and dialogs

[Microsoft dialog guidance](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs) informs short headings, action verbs and optional supporting text. A name prompt needs no repeated field caption or permanent error area. Use [rich text](https://create.roblox.com/docs/ui/rich-text) for fixed menu paths. Measure it with [GetTextBoundsParams](https://create.roblox.com/docs/reference/engine/classes/GetTextBoundsParams). User names and compiler messages stay plain.

Show the picker instructions first. Selecting files has no effect on the open project. Validate unique filenames, UTF-8 and extensions. Use the real compiler with an isolated file handler to check the candidate and its includes. A checked row chooses the main file. Recheck on selection. Show errors by the list and allow explicit import for editing a broken story. When the user confirms, verify any outgoing draft before loading the new sources. Keep the project open on a failed backup. Show the closing project and recovery outcome before the switch.

Use the stored project name for the sidebar, dialogs and recovery list. A missing or blank name displays the translated Untitled. Show the main filename separately. Recovery stays in local plugin settings keyed by Studio user and place ID at mount. Places without an ID share the zero-ID list. No storage migration.

## Project naming

[Zed's rename field](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/project_panel/src/project_panel.rs#L2606-L2629) selects the existing folder name. [VS Code's workspace save dialog](https://github.com/microsoft/vscode/blob/1.100.0/src/vs/workbench/services/workspaces/browser/abstractWorkspaceEditingService.ts#L83-L99) can suggest a workspace or root folder name. [Inky](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/inkFile.js#L159-L177) asks for the main file path on first save.

An ink-luau project has its own folder name. Select the actual name on rename. An unnamed project starts with an empty field and the localized Project name placeholder on rename and first save. The display label and the entry filename stay out of the field. Preserve explicit names including `main` and `Untitled`.

Compare project metadata and source text to the saved revision after a rename, file operation or entry change. Returning to the saved state clears the active backup. Preserve a backup if any other edit remains.

Show a separate asterisk after the sidebar project name while a rename is pending. Reserve space after the visible text, including the ellipsis on a long name. A file edit affects its own marks and the file count. Saving a file leaves the name pending. Reverting the name or saving the project clears its marker. Store the original name with a pending rename in the recovery snapshot. Drafts without that field still open as before.

## Hover and spacing

Use square highlights on flat controls. Keep the shape of filled actions stable on hover. Highlight a file row or an inactive tab as a unit. Keep its smaller actions separate. On the active row and tab, keep the selection color and accent visible.

In Studio, [GuiState](https://create.roblox.com/docs/reference/engine/classes/GuiObject#GuiState) can report a hover beneath a visible menu. Limit highlights and tooltips to the open menu or dialog. Keep checked rows selected on pointer exit. Following [Apple's guidance for icon buttons](https://developer.apple.com/design/human-interface-guidelines/buttons), show the tooltip after a short pause. The 450 ms delay is a local choice.

Align the main toolbar controls at 32 px. Leave 6 px between them. If the translated preview controls exceed the available width, place Back and Restart together on the next line.

## Unicode

[Zed's position indicator](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/go_to_line/src/cursor_position.rs#L114-L138) uses [Unicode scalar counts](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/rope/src/rope.rs#L1335-L1345). Include line breaks. Exclude a trailing line touched only at column one from the line count. Keep the character count when a narrow footer needs to omit the line count.

Use the native TextBox for typing, keyboard movement, selection and deletion. Use Studio's [utf8.graphemes](https://create.roblox.com/docs/reference/engine/libraries/utf8#graphemes) for contextual pointer placement and exclude partial graphemes from search and replacement. A joined emoji can count as multiple code points and move as one. Preserve source bytes without normalization.

## Replacing a saved project

A draft or import stays detached until the project save succeeds. A matching name can refer to a different story, especially in local places that share a draft list. Show the saved name as plain text, warn about files that will be removed and offer **Save as…**, **Cancel** and **Overwrite**. Enter in a name field can open the warning. Only the destructive button confirms it.

Allow replacement only for one readable, marked project with the expected source layout. Check the same folder and revision again at write time. Keep the folder and use the existing Studio undo recording. A failed or cancelled save leaves recovery active. Ordinary project saves, file saves, creation and rename keep their existing collision rules.

For the Studio checks, build `tests/overwrite.project.json`, open the isolated place in Edit mode and run `require(game.ServerStorage.CheckSave)()` from the command bar.
