---
title: Rojo and other editors
description: Keep ink files on disk, edit them in another editor and build them into a place with Rojo.
sidebar:
  order: 6
---
A project of the editor is a folder in `ServerStorage > InkStories`. A [Rojo](https://rojo.space) project can build the same folder from files, so that you can write the story in another editor.

## Files

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Keep the ink files of a story in one folder. `INCLUDE chapter.ink` finds a file by its name.

Save the files as UTF-8. Line endings can be LF or CRLF, and a byte order mark at the start is accepted. Rojo refuses a text file in another encoding.

## Project file

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` keeps `.ink` in the name of each file. Without it Rojo names the objects `main` and `chapter`, and the editor cannot open the project.
- `InkMain` is the name of the main file.
- `Compiled` is the story that the game runs. Without this entry the place has the ink files only: open the project in the editor and choose **Save project to place** to build the story.

## Build

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

The first command is described in [Command line](../../guides/command-line/). Run both again after a change to the files.

A story that you save from the editor in Studio changes the place and not the files.

## Live sync

```sh
rojo serve
```

Connect the Rojo plugin in Studio. A change that you save to a file reaches the place, and a project that is open in the editor follows it. Text that you have not saved in the editor stays. If the same file changed in the editor and on disk, the editor keeps your text as a local draft.

While the project is open, the editor also writes a new build to `Compiled` after such a change, as one step that Studio can undo. The build is made from the stored files. Unsaved text in the editor is not part of it. Files that do not compile leave the stored build as it is. To turn this off, clear **Rebuild after outside changes** in the editor settings.

The status **Files saved. Game uses previous build.** means that `Compiled` is older than the ink files. Run the compile command again. If the project file has no `Compiled` entry, choose **Save project to place**.

When Rojo connects, it writes the files over what the editor saved. Make the changes that you want to keep in the files. This includes `Compiled` when the project file has an entry for it.
