# 0037. Manage projects in this place

18 December 2026. Extends [editor projects](0015-editor-projects.md) and [Studio history](0028-studio-history.md).

**Project > Open project**, the welcome screen and the existing InkOpenProject shortcut share one list of saved projects under the place’s story root. Show the Explorer path, saved name, target file and current project. Put the Explorer selection first and open its selected file when applicable. The project name and file open the project. Separate Rename and Delete buttons act on the saved folder after confirmation. Return to the filtered list after confirming or cancelling. Keep the sidebar’s draft rename and Close actions. Restrict deletion to the list so it always names a saved project.

Use neutral controls to open a review. Match the project trash icon to the file and draft icons, and use the same **Remove starter…** text style in the project list, linked stories and starter overview. Keep red for the final action and for the warning and outline that identify a blocked deletion.

- Rename changes only the folder name. Keep the folder instance, starter bindings, source edits, tabs and preview. The active project’s proposed name fills the field if a rename is pending. Scripts that look up the folder by name may need updating.
- Before deletion, show the saved name and explain what will be removed. Check the project structure, script stubs, ownership and incoming ObjectValues, including links to children. Protect the starter and Ferry markers. Script lookups by name cannot be detected reliably. Leave the root, other projects and local drafts in place.
- Highlight the affected row when a deletion is blocked. Use the actual starter bindings and the same working-story check as Unlink. Point to Linked stories when another story works. For a single binding, offer linking another story or reviewing Remove starter. If no other story works, offer the [removal review](0038-starter-removal.md) directly. Keep unrelated references on the generic warning.
- Review the same folder again at confirmation. Reject conflicting names, changed revisions, unsupported data and externally managed projects. Record each operation as one Studio history entry. Deleting the active project closes a clean editor. With unsaved edits, keep the files open as a draft. Undo can reconnect that draft to the restored folder.

For Studio checks, build `tests/overwrite.project.json` into a fresh local place and run `require(game.ServerStorage.CheckProjects)()` in Edit mode.
