# 0038. Remove the starter and keep the place content

19 December 2026. Supersedes the removal rules in [0024](0024-starter-removal.md) and [0034](0034-unlink-main.md). Extends [project management](0037-manage-projects.md).

## Ownership and history

A project holds a story. The starter scripts connect projects to characters. A character, including the first Noob, may have other uses in the place. A prompt can have another listener. Treat the story and the character as separate from the code that runs the conversation. [ink for Unity](https://github.com/inkle/ink-unity-integration#compilation) and [Dialogic](https://docs.dialogic.pro/getting-started.html) also separate authored dialogue from playback. Neither prescribes a Studio removal policy.

- **Unlink** disconnects a single project. The installed server expects at least one working story, so disable the action if no other link works. Use the same story and prompt checks for the list, project picker and final write. Offer Link project and Remove starter alongside the explanation. Never turn an unlink into an uninstall.
- **Remove starter** removes both generated scripts and their reference trees. No story needs to run after the server is removed. Permit any number of linked stories, including several failed builds. Release the original ownership markers. Keep all projects, characters, prompts, libraries and the platform. Installation can place a new character beside a retained Noob without claiming it.
- **Delete project** removes a single saved folder after confirmation. Show an inline explanation and applicable navigation next to the list if a link blocks deletion. Return to the filtered list after changing the starter. A blocked delete never resumes automatically. A compilation error is independent of whether Studio can verify ownership and structure.

Use one [Studio recording](https://create.roblox.com/docs/reference/engine/classes/ChangeHistoryService) per action. Undo deletion restores the project before Undo removal restores its links. Validate script contents, edit buffers, ownership, metadata, children, incoming references and the exact link targets again before removal. A changed target, newly added link or replaced item invalidates a confirmation. Reject unknown content and managed roots. A name alone cannot prove ownership. Dynamic lookups in game scripts cannot be detected.

## What the dialog needs to say

The question is whether to disconnect every story. Show the scope, the retained projects and characters, and the consequence players can see. A Roblox [proximity prompt](https://create.roblox.com/docs/ui/proximity-prompts) can still display the Talk button after its dialogue handler is gone. Leave it intact because another script can use it. Use the in-game label when describing this effect.

The [GOV.UK details guidance](https://design-system.service.gov.uk/components/details/) reserves disclosure for optional information. Keep the project paths, script tree, platform note and Undo reminder under **Stories and scripts**. Preserve the original review when expanding or collapsing. The two actions are **Cancel** and **Remove starter**. [Microsoft’s dialog guidance](https://learn.microsoft.com/en-us/windows/apps/design/controls/dialogs-and-flyouts/dialogs) supports specific actions and contextual errors in the originating view. A single confirmation protects a change across the place. Do not ask for a separate confirmation for each link.

## Checks

Run CheckSetup, CheckRemoval and CheckLinks in sequence in a disposable Studio Edit place. Check an unchanged and customized character, custom scripts, missing and changed targets, a broken build, a disabled prompt, Main attached and detached, reinstall, and both Undo and Redo. Exercise the picker with a late link at confirmation. At 640 × 360 with the largest text, the initial removal message and both actions must fit without scrolling. Expanded content can scroll.
