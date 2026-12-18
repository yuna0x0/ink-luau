# 0040. Optional dialogue starter

InkStudio 0.4.1, 19 December 2026. Supersedes the automatic setup screen in [0021](0021-place-setup.md). Extends [0039](0039-text-sources.md).

## Entry points

Open the project screen or the selected project. Offer **Set up NPC dialogue…** on the empty screen in a new place. Keep **Project > Dialogue starter** for existing places. Remove the per-user, per-place skip setting. Opening the editor expresses no intent to add game scripts.

Name the story, character, scripts and libraries before installation. Leave versions and paths in **Libraries**. Keep the existing review for conflicting place contents. Explain Script Injection at the point where the user can choose whether to install. This follows [contextual permission requests](https://developer.android.com/training/permissions/requesting) and [Roblox's script modification permissions](https://devforum.roblox.com/t/introducing-plugin-script-modification-permissions/877312).

## Failure handling

Let Studio enforce access on the requested operation. Never write a test script to probe permission or cache Studio’s answer. Cancel failed recordings. Distinguish a busy recording, a [native denial or permission prompt](https://devforum.roblox.com/t/how-do-i-fix-this-plugin-denied-script-inject-permission/1836563) and other exceptions. Keep the original error in Output. An unrecognized message must never direct a user to grant access. A retry uses the same validation and ownership checks as the initial operation.

## Verification

In Studio 0.751 with the Store build of InkStudio 0.4.0 and **Script Injection Denied**, project and file saves, preview, reopening, rename, deletion, Undo and Redo worked. Both supported legacy wrappers converted to text with unchanged source and compiled values. Installing the starter or InkRoblox failed without leaving new place content. The v0.1.0 Ferry conversion is a separate operation that rewrites a server script.

For a new build, run the prepared Studio tests, including simulated permission errors and a failed install after the first library. Repeat the native check with the installed Store build in a disposable place. Check a fresh prompt, persistent denial, cancel, retry and rollback. A local plugin or test harness cannot establish the Store permission state.
