# Changelog

## InkStudio 0.5.4 (2026-12-28)

- **Project > Libraries** recognizes both the new `@rbxts` packages and the previous `@yuna0x0` packages. Use npm to update package-managed copies.
- InkStudio bundles ink, InkRoblox and InkDebugger 0.2.2. Updating a verified 0.2.0 or 0.2.1 model changes its version labels and keeps the modules in place. The dialogue starter stays at 0.2.0.

## 0.2.2 (2026-12-28)

- The roblox-ts packages move to the `@rbxts` organization. [Update dependencies, imports and Rojo paths together](https://ink-luau.yuna0x0.com/roblox/roblox-ts/#migration). Existing projects can keep their locked versions until they migrate.

  | Previous npm name | New npm name |
  | --- | --- |
  | `@yuna0x0/ink-luau` | `@rbxts/ink` |
  | `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
  | `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

- InkRoblox loads `@rbxts/ink` at the same version. InkDebugger requires the matching InkRoblox peer. Map the two shared packages individually in Rojo and keep InkDebugger under `ServerScriptService` only.
- Wally and pesde keep their package names. The runtime API, compiler and story format are unchanged. [The Last Ferry](example/Ferry.rbxl) bundles the 0.2.2 libraries.

## InkStudio 0.5.3 (2026-12-20)

- Right-click a file in the sidebar to discard its changes. Right-click the count beside **Filter files** to discard all changes. Both actions ask for confirmation.
- An empty Find field keeps its focus highlight when you expand or collapse Replace.
- In Find and Replace, you can start a drag in the blank space after the text to select it.
- **Find in selection** keeps the search range shaded as you move between matches.
- History menus scroll beside the field and show line breaks as `\n`. Selecting an entry restores the original text.
- In **Settings**, choose **Clear…** beside **Find and replace history** to see entry counts and clear either list or both.

## InkStudio 0.5.2 (2026-12-20)

- **Settings > Clear Search & Replace History** clears either history or both while keeping the text in the fields.
- In Find and Replace, ↑ recalls an older entry from the first line and ↓ moves forward from the last line. Going past the newest entry restores the draft. The arrows move the cursor between lines within the field.

## InkStudio 0.5.1 (2026-12-20)

- **Find in selection** is now a toggle between the match arrows and the close button. Select text in the story and turn it on to restrict Find and Replace. The icon stays highlighted until you turn it off or close the search. Toggling the scope keeps the query, replacement and editor height.

## 0.2.1 (2026-12-19)

- `compile` reads UTF-16 and UTF-32 files that start with a byte order mark, for the main file and for includes. A file in another encoding that is not UTF-8 stops with an error that names it.
- ink, InkRoblox and InkDebugger have no code changes. They carry the shared version 0.2.1.

## InkStudio 0.5.0 (2026-12-19)

- A replacement with a line break keeps the rows of the source aligned. Carriage returns from a paste or from a key press are stored as line feeds in the source, the search field and the replacement field.
- In Find, Enter goes to the next match and Shift+Enter goes to the previous match. In Replace, Enter replaces one match and advances. Shift+Enter inserts a line break. Ctrl+Enter, Alt+Enter and Command+Return insert a line break in either field. Both fields accept multiline paste, grow up to five lines and have a menu for recent entries and line breaks.
- Find starts with the selection or the word at the cursor. **Edit > Find in selection** limits both search and replacement to the selected text. **Next match** and **Previous match** reuse the last query. All three commands can be assigned shortcuts in Studio.
- Import reads UTF-16 and UTF-32 files that start with a byte order mark. A saved project whose sources have Windows line endings or a byte order mark opens with clean text, and one with sources in another encoding is refused with the name of the file.
- A project that has sources and no compiled story, such as one built from files with Rojo, opens in the editor. **Save project to place** writes its build.
- An open project follows changes that another tool makes to it in the place, such as a Rojo sync or an edit in Explorer. Unsaved text in the editor is kept. If the same file changed in both, the project stays open as a draft.
- After another tool changes the files of the open project, the editor writes a new build from the stored files, as one undo step in Studio. Files that do not compile keep the last build and mark it as not current, as a save does. The setting **Rebuild after outside changes** turns this off.
- The status reads **Files saved. Game uses previous build.** when the stored build does not match the stored files, for example after a sync of files that do not compile, or of any ink file while the setting is off. **Save project to place** writes the current build.
- New guide in the documentation, **Rojo and other editors**: the project file that builds an editor project from ink files, the two build commands, live sync, and the accepted line endings and encodings.
- The bundled libraries are 0.2.1, with the same code as 0.2.0. **Project > Libraries** offers **Update** for libraries at 0.2.0. That update changes the version labels and keeps every module in place. The dialogue starter remains at 0.2.0.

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
