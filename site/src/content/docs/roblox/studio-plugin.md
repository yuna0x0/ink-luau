---
title: Studio plugin
description: Write, preview and save ink stories in Roblox Studio.
sidebar:
  order: 1
---

## Install

1. Build the plugin with `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Copy `InkStudio.rbxm` to the local Plugins folder of Studio and restart Studio.
3. In edit mode, open **ink** in the Plugins toolbar.

## Write a story

- Try the example, click **New** for a new story, or click **Import** to select `.ink` files in UTF-8. Select the main file and all its includes together. File names must be unique across folders.
- The plugin starts with `main.ink` if there is one, otherwise with the first file. Select a tab and click **Set main** to change it.
- The tabs are the open files. **×** closes a tab, and the file stays in the project. The list button before the tabs shows all files of the project. Open a file there, or click **Rename** or **Delete**. A double-click on a tab also renames its file. A deleted file leaves the place when you save.
- **+** adds a file, with its `INCLUDE` line in the main file. Renaming or deleting a file also changes the lines that include it. The main file cannot be deleted.
- Click a suggestion to insert it, and a message at the bottom to jump to its line. The line and column of the cursor are in the bottom corner.

## Preview

The preview follows after a pause in typing and keeps the choices made so far.

- **Play** chooses a knot or stitch to start from.
- **Back** goes back to an earlier choice.
- **State** shows the variables.

The preview has no functions of the game. An `EXTERNAL` function uses its [fallback in ink](../../guides/game/#external-functions).

## Save

Click **Save to place** after the story compiles, then save the place in Studio. Until then, changes are only in memory. Files that you imported do not change.

The project is in the Explorer under `ServerStorage.InkStories`. Double-click one of its files to open it in the ink editor. The files are module scripts without code, so Studio can ask you to allow the plugin to add scripts. To open the editor with a key, set one for **Open ink editor** in **File > Customize Shortcuts**.

## Use the story in a game

`Stories.read` returns the compiled story of a project, for [`Server`](../games/) or for `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Language

The plugin uses the language of Studio (**File > Studio Settings**, **Language**): German, English, Spanish, French, Indonesian, Italian, Japanese, Korean, Polish, Brazilian Portuguese, Thai, Turkish, Vietnamese, and Simplified and Traditional Chinese. Other languages show English. Restart Studio after a change. Messages of the ink compiler are in English.
