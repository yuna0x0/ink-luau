# Changelog

## InkStudio 0.4.5 (2026-12-19)

- The search button in the top bar opens and closes the search bar. It is highlighted while the search bar is open.
- Escape in the source closes the search bar and keeps the cursor in the source. An open menu or suggestion list closes first.
- The bundled libraries and dialogue starter remain at 0.2.0.

## InkStudio 0.4.4 (2026-12-19)

- **Set up NPC dialogue…** appears and disappears while the welcome screen is open. It follows projects and starter objects that you add, remove or restore with Studio Undo and Redo, so the editor does not need to be reopened.
- The welcome screen checks a large place faster when it opens.
- The bundled libraries and dialogue starter remain at 0.2.0.

## InkStudio 0.4.3 (2026-12-19)

- **Set up NPC dialogue…** stays on the welcome screen when you install libraries first or already have a character named Noob. The setup dialog explains any conflicts before installation.

## InkStudio 0.4.2 (2026-12-19)

- **Project > Libraries** lets you remove an unchanged library managed by InkStudio. The editor protects InkRoblox while the dialogue starter needs it. Removing InkDebugger keeps dialogue working. Reinstalling it can reconnect the starter. Both actions support Studio Undo and Redo.
- The Last Ferry download and story source follow `main`. The example opens in InkStudio 0.4.0 and later without a format update.

## InkStudio 0.4.1 (2026-12-19)

- The editor opens on the project screen. Choose **Set up NPC dialogue…** in an empty place or **Project > Dialogue starter** to install the optional game scripts.
- Starter and library reviews explain when Studio needs **Script Injection**. If Studio blocks the scripts, the editor explains how to retry. Busy sessions and other failures have separate messages.

## InkStudio 0.4.0 (2026-12-19)

- Saving `.ink` files writes text without creating scripts or requesting script access. Use **Project > Open project** or select a file in Explorer and open the editor. Double-clicking a file no longer opens ink.
- Opening an older project offers **Update and open**. Back up the place first. Custom scripts that read source files must switch from `file.Text.Value` to `file.Value`. The compiled story and starter links stay in place. Studio Undo restores the previous format.
- The bundled libraries and dialogue starter remain at 0.2.0.
- The project trash icons and **Remove starter…** use neutral colors. The final confirmation buttons stay red.

## InkStudio 0.3.0 (2026-12-19)

- **Project > Open project** now lets you rename or delete a saved project without opening it. The list marks the current project and shows the folder path in Explorer.
- If a starter link blocks deletion, the editor highlights the project and offers the relevant actions.
- **Remove starter** disconnects every story and removes the two scripts in one Undo step, even when no story can run. All projects, characters and Talk buttons stay in the place.
- Studio Undo and Redo cover renames and deletions. If you delete the open project, unsaved edits stay open as a draft.
- The bundled libraries and dialogue starter remain at 0.2.0.

## InkStudio 0.2.1 (2026-12-18)

- Drag up from the blank space below the last line to select text from the end of the file. Clicking after scrolling keeps the view in place.
- The Libraries panel shows the editor and bundled libraries at their own versions. Existing 0.2.0 libraries need no update.

## 0.2.0 (2026-12-18)

### Studio editor

- **Project > Dialogue starter** adds a movable Noob, a Hello story and multiplayer dialogue. The optional tour covers editing and playtesting. Choose **Use folders** to store stories without script access.
- Use **Linked stories** to connect other projects to NPCs. Unlink any story, including Main, while one working link remains. Unlinking keeps the project and NPC.
- **Remove starter** previews the scripts and character it can remove. Stories, libraries and unlinked characters stay in the place.
- **Project > Libraries** shows versions and who manages each copy. Review an update before replacing a verified older copy. Bundled ink updates with InkRoblox. Package-managed copies stay read-only.
- When setup is blocked, **Add dialogue** stays visible with the reason. Undo and Redo refresh open views and preserve conflicting edits as drafts.
- InkStudio asks before replacing a project with an import or recovered draft. **Save as…** keeps both copies.
- Up and Down remember the cursor column across short lines and move to the start or end at file boundaries.

### Multiplayer and debugging

- `Server.group` keeps each story’s variables and progress separate. One player save holds all stories by ID and version. Single-story games can keep `Server.new`.
- Back up saves before using `legacyStory` to migrate a single story. Older servers cannot read grouped saves.
- InkDebugger shows variables in Studio’s Server view. The optional panel supports viewing or editing. Use `attach` for one server or `attachGroup` to follow the active conversation. Servers with a story store are excluded.
- Death closes dialogue. Prompts recheck distance before accepting a choice. With a store, disconnecting saves the last completed turn and rejoining gets a new save lock.
- Open *The Last Ferry* in InkStudio or convert the original v0.1.0 place. Tickets and coins now save with the story.

### Packages and APIs

- Install InkRoblox and the optional server-side InkDebugger with Wally, pesde or npm. The npm packages include roblox-ts declarations. The pesde tool `yuna0x0/ink_cli` compiles stories and exports translations with Lune.
- For direct source imports, use `modules/ink/src` and `modules/roblox/src`. Use `roblox.project.json` to build InkRoblox with ink included.
- `Stories` lists and inspects saved projects. `tryRead` reports failed builds. Set `InkStoriesRoot` to `true` before renaming the folder under ServerStorage.
- `ObserveStory` follows turns alongside game callbacks. Check readiness, storage and variable editing with `IsReady`, `UsesStore` and `CanEditVariables`. Custom UIs can check turn IDs and dialogue view state.
- `ink.Compatibility` checks story and save formats in Luau and roblox-ts. The API reference now separates ink, InkRoblox and tools. The overview and Studio guide cover all 15 languages.

## 0.1.0 (2026-12-17)

- Added the [documentation](https://ink-luau.yuna0x0.com) with guides in 15 languages, an API reference and a playground.
- Added `InkRoblox`: runs a story for each player on the server, with saves, a dialogue UI and translations, and an example place.
- Added the Lune command `strings`, which collects the texts of a story for translation.
- Added a Studio editor in 15 languages with named projects, multi-file import, an outline, movable tabs, find and replace, and separate interface and code size settings.
- Preview choices and tags, step back, inspect variables and jump to diagnostics. Save a project or an individual file to the place and recover local drafts.
- Protected a newer player save from an older server retrying a timed-out release.
- Added the ink compiler, source diagnostics, roblox-ts declarations and a Lune command for compiling `.ink` files to JSON.
- The ink runtime: plays stories compiled by the official ink compiler, and saves and loads their state. Ported from ink 1.2.1 plus one commit (`4011b8c0a0`).
- Preserved subnormal floats in Roblox Studio.
