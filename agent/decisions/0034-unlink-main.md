# 0034 Unlinking the original starter story

2026-12-18. Extends [story groups](0033-story-groups.md) and [starter removal](0024-starter-removal.md).

The starter needs one usable story. Main is the ID of the first binding. Giving its ID to a different project would change what the debugger shows and risk misidentifying saved progress in custom code. Keep surviving IDs and references intact. The stock starter has no store. Games with a store need to migrate records before retiring an ID.

## Editing links

- Use the original Project and NPC references while Main is connected. A single Main keeps the single-story server and inspector layout.
- In a version 2 starter, disconnecting Main clears both values and marks the script with InkMainDetached. Release the original project and NPC from starter ownership in the same Undo recording. An explicit marker distinguishes a deliberate unlink from missing objects.
- Keep the remaining StoryLinks and use a group even for a single remaining ID. Recheck the reviewed references, project data and usable prompt before unlinking. Keep characters, prompts and projects. A prompt may also have its own game logic.
- Keep the local starter script in place. Earlier previews and edited handlers cannot use the new link writer. A matching name alone never identifies an installation. For an occupied target, show the conflict and stop.

## Removal

Opening removal shows a review. If several links still exist, ask the developer to choose which one to keep first. An unlink has its own confirmation and Undo entry. Always revalidate the removal tree on confirmation.

- With Main alone, review the original Noob, server and client. Clear the starter markers on the retained story.
- After unlinking Main, review only the server and client with their reference trees. No remaining project or character becomes starter property. An ObjectValue target is outside the removal tree.
- Block unverified, customized or externally managed removal roots and detected incoming references. Dynamic paths in game scripts cannot be verified this way. The review asks the developer to check dependencies.

In a disposable Edit place built from `tests/overwrite.project.json`, run `CheckSetup`, `CheckRemoval`, then `CheckLinks`. The checks cover name collisions, stale links, a renamed survivor, malformed story data, relinking, removal and history.
