# 0051. Discard edits in InkStudio

20 December 2026. Extends [project handling](0015-editor-projects.md), [file saves](0016-editor-save-import.md) and [Studio history](0028-studio-history.md).

Left-click the count beside **Filter files** to filter edited files. Right-click it for **Discard all changes…**. The project name menu also offers this action because a change to the main file, a project rename or a deletion can leave the count at zero. A sidebar file offers **Discard changes…** beside the file save action when the file can be restored independently.

Use the [shared confirmation rules](../rules/editor-ui.md). Name the target. Warn about removal of new files and changes to INCLUDE lines where applicable. Confirm only if the reviewed files, entry point, name and saved revision still match.

Restore the last saved revision in the editor. A file save advances only that file. For a new project, example, import or restored draft, use the state at opening. After a conflict, use the last known revision of the original folder and keep the editor detached. Never write to the place during discard.

Restore original names and update INCLUDE references. A new file can be removed only if a main file remains. When an old name is occupied, omit an unsafe single-file action. A project discard restores deleted sources, project name and entry point. Follow renamed tabs and keep other edits, their undo history and their recovery data. Clear the active backup when the project is clean.

## Replace toggle

Studio reports [FocusLost](https://create.roblox.com/docs/reference/engine/classes/TextBox#FocusLost) before the Replace arrow receives the press. Restoring focus on press still allowed the border and placeholder to flash.

When the user presses the arrow with Find empty, keep the active border and the invisible lines used for history navigation. Restore native focus on press and toggle the row on activation. This uses existing input events without a timer or per-frame check. Other clicks clear the highlight normally. Expanding with a query moves focus to Replace.

Studio briefly reports [CursorPosition](https://create.roblox.com/docs/reference/engine/classes/TextBox#CursorPosition) as -1 in both a plain TextBox and the Find field. Keep the native caret. A separate caret could overlap it when focus returns.
