# 0024 Dialogue starter and removal

2026-12-17. Extends the [starter tour](0023-starter-tour.md).

## Entry points

Group **Libraries** and **Dialogue starter** under **This place** in the Project menu. A game with its own scripts can install just the libraries. In the Ferry example, the second action opens the example or offers conversion. Keep **Remove starter** inside the installed starter's overview.

## Review and confirmation

Use a read-only [tree view](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/tree-view) for the actual character, server script, client script and their descendants. Display each root under its Explorer path. Capture the list when review opens. Require a [separate confirmation](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs) and let Cancel return to the overview.

Compare the linked instances with the bundled template, including source, edit buffers, attributes, tags, descendants and writable properties. New installations share an ID. An older unnumbered set must match the same template. A whole-model move before review is allowed. Recheck identities, parents, names and pose before writing. Block unverified changes and references found through [ReflectionService](https://create.roblox.com/docs/reference/engine/classes/ReflectionService). This check cannot detect every dependency, including scripts that find an object by name.

Detach the three roots and clear the starter markers on the retained story in one [Studio recording](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService). Keep all projects and libraries. In an empty place, keep the generated platform so the scene still has ground. Mention it only when the marked part is present. A subsequent installation uses the next free project name.

## Verification

In a disposable local place built from `tests/overwrite.project.json`, run the [setup checks](0021-place-setup.md#checks), then run `require(game.ServerStorage.CheckRemoval)()` in Edit mode. It changes the test story, checks blocked removals, exercises Undo and Redo, and installs a second story.
