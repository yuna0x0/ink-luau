# 0028 Refresh after Studio Undo and Redo

The editor has two histories. Typing uses the editor's per-file history. Studio restores saved objects with [ChangeHistoryService](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService#OnUndo).

## Refresh scope

Listen to OnUndo and OnRedo for InkStudio recordings. Combine related work in a 50 ms window. While the widget is hidden, keep the pending flags and refresh once on return. Disconnect at unload.

| Recording | Views that can change |
| --- | --- |
| `InkLibraries` | Libraries and Dialogue starter |
| `InkSetup`, `InkRemoveStarter` | Libraries, Dialogue starter, project picker and current project |
| `InkSave`, `InkRenameProject`, `InkDeleteProject` | Project picker, current project and starter story name |
| `InkSaveFile`, `InkUpdateProject` | Current project |

Only render an open dialog. Keep the filter and scroll offset where possible. Invalidate a library confirmation after a related change. While reviewing library data, also watch the listed roots for ownership, path and structural changes and check additions at the usual installation location. Do not subscribe to changes on every script in the game. Continue to check the target at confirmation time.

## Open project

Read the original folder and compare it with the last saved revision. Follow restored source changes in clean files. Keep local edits to other files. If the project disappears or a local edit conflicts with a restored file, keep the working copy as a draft. Undo of a [format update](0039-text-sources.md) detaches the draft until Redo restores the supported layout. A detached save uses the existing overwrite review and cannot overwrite an older format. Only reattach to the original folder after a matching revision returns. Never reattach by name alone.

Third-party recordings and arbitrary manual source edits are outside the automatic refresh guarantee. Keep the existing checks before saving or modifying place contents.
