# 0015 Projects, source files and Studio integration

2026-12-16, reviewed for release preparation on 2026-12-17. Supersedes the project menu, entry deletion, recovery and tab details in [0013](0013-editor.md) and [0014](0014-editor-commands.md).

## Project boundaries

Inky separates [project and included-file commands](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/main-process/appmenus.js#L176-L207). Its [project save](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/inkProject.js#L311-L354) covers the main file and includes. [VS Code](https://code.visualstudio.com/docs/editing/workspaces/workspaces) identifies the workspace in Explorer. Use a single active project. Put its name above its files and in the window title. Keep the new file action beside the list. Group the current project's Rename and Close commands under its name. Use text in menus, with recognizable symbols for files and outline kinds and tooltips for compact controls. See [VS Code context menus](https://code.visualstudio.com/api/ux-guidelines/context-menus) and [icon usability](https://www.nngroup.com/articles/icon-usability/).

- Start empty. New asks for a name and creates an empty `main.ink`. Open lists saved projects in this place. Import reads a set of Ink sources from disk, or a separate command for selected StringValues. Disk files are never written. The example is explicit.
- Closing a tab keeps its file. Changing the main file only changes the entry point. Removing it requires a replacement unless it is the last file. Deleting the final source closes the project locally. Deleting a source never removes the saved project folder. [Open project](0037-manage-projects.md) has a separate command to delete a saved project.
- A project name and its entry filename are independent. The Rename project command for the current project changes its draft. Save applies it to the same folder, with a duplicate-name check and a [single Undo recording](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService#TryBeginRecording). Code that looks up the old folder by name needs a manual change. Detect external renames and source edits before writing.
- Save writes all sources, even when the compiler reports errors. Keep the last successful JSON and flag a failed compile. No JSON exists before the first successful build. Users still [save their place in Studio](https://create.roblox.com/docs/projects/place-files).
- Name fields show the Ink suffix. Keep UTF-8 names intact. In a Studio probe, a ModuleScript name was truncated to 100 bytes even inside a Unicode character. Check before creating a source or project.

Click or right-click the project name or folder icon at the top of the sidebar for **Rename project** and **Close project**. Both menus use the same close confirmation and draft check. Closing a project leaves its saved folder in the place.

## Welcome screen

With no project open, show New project, Open project, Import project and Open example under the blob cat. These cards run the same commands as the Project menu. The toolbar shows **Local drafts** when drafts exist.

When the last tab closes, keep the project open and the sidebar available. Center **New file** below the cat. The sidebar already lets the author reopen a file. Keep **Rename project** and **Close project** together in the two project menus. The empty file pane has no separate project management commands.

[Zed](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/workspace/src/pane.rs#L4633-L4661) keeps the empty pane when a folder is open and binds a double-click in its [central pane](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/workspace/src/workspace.rs#L2039-L2051) to New File. [VS Code](https://github.com/microsoft/vscode/blob/1.100.0/src/vs/workbench/browser/parts/editor/editorGroupWatermark.ts#L45-L68) separates its empty window from its open workspace and puts [Close Folder and Close Workspace](https://github.com/microsoft/vscode/blob/1.100.0/src/vs/workbench/browser/actions/workspaceActions.ts#L419-L437) in File. [Inky](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/inkProject.js#L26-L39) shows the main file when starting a project. These are command locations. They give no usage counts.

## Opening from Explorer

Roblox's [plugin guide](https://create.roblox.com/docs/studio/plugins#check-user-selection) pairs an explicit action with the selection. [SelectionChanged](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/Selection.yaml#L158-L167) cannot distinguish a folder double-click from ordinary browsing. Keep Studio's folder behavior. The toolbar and assignable action use a selected project or source. The picker works without a selection and includes projects saved with folder-only sources.

Opening an included file loads its whole project and focuses the file. In the current project, reuse the live buffer, including locally renamed files. Switching projects requires confirmation. Recheck the destination before leaving. Do not replace the current buffer on a stray selection, a failed backup or a cancelled dialog.

[Plain text files](0039-text-sources.md) have no native script tab. InkStudio 0.4.0 removes native tab interception, locking and closing. Select an existing file and invoke the plugin or use the project picker. Only opening an old project can offer a format update.

## Recovery and sizes

[VS Code hot exit](https://code.visualstudio.com/docs/editing/codebasics#_hot-exit) and its [backup tracker](https://github.com/microsoft/vscode/blob/main/src/vs/workbench/services/workingCopy/common/workingCopyBackupTracker.ts#L144-L189) distinguish local backups from saving. [Zed's recent projects](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/recent_projects/src/recent_projects.rs#L1435-L1467) and [Microsoft document recovery](https://support.microsoft.com/en-us/office/collab-files/recover-your-microsoft-365-files) inform the compact list. Each row identifies one project, timestamp, main file and file count. Restore opens an independent copy. Deletion requires confirmation.

[PluginGui close](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/PluginGui.yaml#L45-L78) is a widget event. [Plugin.Unloading](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/Plugin.yaml#L1086-L1102) is a final cleanup opportunity. Write in advance on edits, with a one-second throttle, flush on hide and unload, and verify the full draft before switching. Keep eight slots per user and place, including every source, the entry, current file, project name and modified flags. Places with ID zero share the list. This is best effort. [GetSetting](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/Plugin.yaml#L395-L410) and [SetSetting](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/Plugin.yaml#L918-L937) can fail silently across windows. Recheck apparently free slots, remember occupied slots, compare before clearing, and read back writes. There is no atomic lock across Studio windows.

The size settings are independent of project data. Interface 16 and code 14 are the defaults. The [Studio font](https://create.roblox.com/docs/reference/engine/classes/Studio#Font) returned a QFont inaccessible to the plugin on this installation. Match the observed [Fira Mono](https://devforum.roblox.com/t/new-default-code-font-in-studio-fira-mono/1304962) metrics at 14 pt with a 17-pixel line. The bundled glyph sheet covers printable ASCII lines up to 150 bytes. Native Code rendering handles tabs, Unicode, longer lines and image failure. Settings are manual and local to the plugin.

## Studio shortcuts

[PluginAction](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/PluginAction.yaml#L7-L16) exposes a command through Customize Shortcuts. The Studio API in this build accepts an action ID, text, status tip, icon and a flag allowing binding. It has no argument or property for a default shortcut. Register Open ink editor, Open project, Save project to place, Close tab, Find and Replace. Keep the focused TextBox handlers for the keyboard events Studio delivers. Leave global bindings, including Studio Save, to Studio.

## Tab interaction

[Zed](https://github.com/zed-industries/zed/blob/94963a084a8d8af389f44932d9ae0f967212548b/crates/workspace/src/pane.rs#L2953-L3002) provides auxiliary close and drop feedback. [VS Code](https://github.com/microsoft/vscode/blob/1.100.0/src/vs/workbench/browser/parts/editor/multiEditorTabsControl.ts#L1244-L1271) uses tab midpoints for insertion. Use [widget-relative input](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/PluginGui.yaml#L95-L109), actual tab widths, edge scrolling and a drop indicator. Release outside the strip or lose focus to cancel. Open next to the active tab. Closing the active tab returns to the last visited file. Closing a background tab keeps focus on the current document.

[Inky](https://github.com/inkle/inky/blob/3d46aa92bf1572797f35d338bf75e37bb047f2e3/app/renderer/inkFile.js#L147-L155) keeps editing state per file. Keep source and edit history independent of tab order. Mark edited files in tabs and in the sidebar and let the user filter by the count. Keep the project warning separate, since deletion, a new entry or a new project name can change the project without changing a file's text.
