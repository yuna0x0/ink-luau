# 0044. Live welcome shortcut

InkStudio 0.4.4, 19 December 2026. Extends [0043](0043-welcome-shortcut.md).

**Set up NPC dialogue…** follows the place while the welcome screen is open. `Setup.canOffer()` stays the rule. The setup dialog keeps its own installation review, so a shortcut that is briefly out of date cannot write to the place.

## When the place is followed

`SetupOffer.watch` runs only while the editor is visible and no project is open. Starting it searches the place once. Stopping it disconnects every listener and cancels a pending update. Changes within 100 ms lead to one update.

What is followed depends on the current answer.

| State | Followed |
| --- | --- |
| One marked project or starter object hides the shortcut | The attributes and ancestry of that object and the attributes of its ancestors. Nothing else in the place. |
| Nothing hides the shortcut | Additions to the searched services, with one class and attribute check for each added object. The attributes of up to 32 selected folders, scripts and models. Up to 8 objects that lost their marker during this watch, so that Undo and Redo of that edit need no search. |
| Either | Children named `ferry`, `Server` and `InkRoblox` arriving at or leaving the three services of the v0.1.0 example, and renames of its parts once found. |

The place is searched again after any Studio Undo or Redo, after an InkStudio recording finishes, when the followed object stops counting and when `InkBackup` or `InkLibrary` changes on a selected object. The search is skipped while the known object still counts.

## Search

`Libraries.findProjectOrStarter` asks the engine for objects with either marker through [Instance:QueryDescendants](https://create.roblox.com/docs/reference/engine/classes/Instance#QueryDescendants) and passes every result through `Libraries.isProjectOrStarter`. If the query raises, it reads all descendants as before. The check still reads names, classes and attributes only.

## Limits

These cases are found by the next search, not at once:

- A script or another plugin sets a marker on an existing object that is not selected.
- A rename completes the v0.1.0 example.
- A marked object moves out of a backup folder within the same service.

The [change signals](../knowledge/roblox-limits.md#change-signals) of Studio 0.751 are the reason. There is no place-wide signal for attribute changes, and a listener on every object was ruled out.

## Verification

Studio 0.751 on macOS, Edit mode, with the plugin modules mounted in a dock widget of a local test place.

- The setup suite follows the watch through additions, removals, marker edits on selected and former objects, backups, the v0.1.0 example, recordings, Undo, Redo, a cancelled update and 51 starts. After each step the answer equals `Setup.canOffer()`.
- In the editor window the shortcut followed saved and deleted projects, a starter installed from the shortcut, a partial starter, Undo and Redo. A project or partial starter kept it hidden. Libraries and an unrelated Noob kept it shown.
- In a place with 127,875 objects the search took 22 ms in 0.4.3 and 4.4 ms in 0.4.4. An idle watch ran no search and no check, and frame times matched a stopped watch. Adding 20,200 objects ran 20,201 checks, 2.9 ms in total, and no search. With a project in the place the same edit ran no check. A hidden editor ran nothing.

Undo and Redo were called through `ChangeHistoryService`. Attribute edits used `Selection:Set` and `SetAttribute`. The Properties window, the Undo shortcut, Windows and a Store installation were not exercised.
