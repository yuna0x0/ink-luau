# 0046. Line breaks in search, line endings and encodings of sources

InkStudio 0.5.0, 19 December 2026. The command line part ships with shared release 0.2.1, prepared together with it (see [0027](0027-library-updates.md#a-release-with-the-same-code)). Extends the search controls in [0014](0014-editor-commands.md#find-and-replace) and the import rules in [0016](0016-editor-save-import.md). Requested by the owner.

For the current key bindings, Enter handling and selection rules, see [0047](0047-search-commands.md). The keyboard checks below describe the earlier candidate.

## What went wrong

A replacement that contained a carriage return put that byte into the source. Studio draws a carriage return as a line break inside a text object, and the editor draws one text object per row, so every row with the byte was drawn over its neighbours. The stored text, the cursor positions and the preview were computed from rows split at `\n` only.

A carriage return reached the replacement field in two ways on macOS, both reproduced in Studio 0.751:

- Option+Return and Command+Return in a single-line `TextBox` type `\r` into it and then report `FocusLost` with `enterPressed`. The second step ran the replacement with the new byte in it.
- A paste keeps the line endings of the clipboard. A `\r\n` from another program stays `\r\n` in the field, and also in the source box.

The same paste into the source broke the display without any search.

## Text in the editor

Source text is UTF-8 without a byte order mark and with `\n` between lines. `Editing.breaks` turns `\r\n` and a lone `\r` into `\n`. It is applied wherever text enters:

| Entry | Where |
| --- | --- |
| Typing and pasting in the source | `CodeView.sync`, with the cursor and the selection moved by `Editing.shift` |
| The search and replacement fields | `Commands`, on every change of the field |
| Import and **Open files from Explorer** | `Project.text` through `Project.fromFiles` |
| A saved project | `Project.text` in `Storage.snapshot` |
| A recovered draft | `Recovery` when the draft is decoded |

`Project.text` also decodes the bytes with `Encoding.decode` and refuses text that is not valid or contains a NUL byte, with the message that names the file. A saved project is checked the same way since this change, because a `StringValue` can be written by a script or a sync tool.

A stored source with other line endings is not rewritten when the project is opened. The editor works on the normalised text and the project counts as saved. The stored value changes the next time that file is saved.

There is no setting for the line ending or the encoding. Sources live in `StringValue` objects and the editor has no export to a file, so one internal form is enough. The compiler and the runtime read the same strings.

## Encodings

`inklecate` reads files with `File.ReadAllText`. Checked with the reference build in `tools/reference`: LF, CRLF, a UTF-8 byte order mark, and UTF-16 LE and BE with a byte order mark all compile to the same JSON. A file with carriage returns only fails, and so does UTF-16 without a byte order mark. Latin-1 compiles with U+FFFD in place of each byte that is not UTF-8.

`Encoding.decode` reads bytes the same way: a byte order mark selects UTF-8, UTF-16 LE or BE, or UTF-32 LE or BE, and a file without one is UTF-8. The result is UTF-8 without the mark. One difference is intended: bytes that are not valid in the encoding give an error and not U+FFFD, because the replacement changes the text of the story without a message. An unpaired surrogate, a length that is not a multiple of the unit and a value above U+10FFFF are errors.

The module exists twice with the same content, as `plugin/core/Encoding.luau` and `modules/cli/src/encoding.luau`, and a test runs both. The plugin and the command line package are built separately and neither can require the other. The compiler library in `modules/ink/src` is unchanged. It carries the shared version 0.2.1 ([0036](0036-component-versioning.md)). It already removes a UTF-8 byte order mark and reads `\r\n`.

| Entry | UTF-8, with or without the mark | UTF-16 or UTF-32 with the mark | Other bytes |
| --- | --- | --- | --- |
| Import in the editor | Accepted | Converted | Refused with the name of the file, nothing imported |
| A saved project | Accepted | Converted | Refused with the name of the file |
| `compile` on the command line, main file and includes | Accepted | Converted | Error with the path, exit code 1 |

A file in a single-byte or double-byte code page with ASCII only is the same bytes as UTF-8 and is accepted. Before this change the command line passed Latin-1 bytes into the JSON and failed on UTF-16 with a parse error.

## Rojo

Checked with Rojo 7.8.1. A sync rule with `"use": "text"` turns a file into a `StringValue`. Rojo puts the bytes of the file into `Value` unchanged, so a byte order mark and `\r\n` arrive in the place, and it refuses a text file that is not UTF-8. Its source normalises line endings for Lua files only.

| Layout | Runtime | Editor |
| --- | --- | --- |
| `Sources` from a folder with `"suffix": ""`, `Compiled` from a file built with the command line | Reads the story | Opens, with normalised text |
| The same with `"suffix": ".ink"` or no suffix, which names the sources `main` and `chapter` | Reads the story | Refuses: expected an .ink file |
| Sources only, no `Compiled` | No story | Failed with "Missing ink data" before this change. Now opens as a project without a build, and **Save project to place** writes the build |

`Storage.open` returns `json = nil` and `failed = true` for a project without `Compiled`. The JSON that the editor wrote for the test project is byte for byte the JSON of the command line.

A place built by `rojo build` held a source of 370,920 bytes and a compiled story of 419,004 bytes in one `StringValue` each. The editor and the runtime read both. A script cannot assign that much: `Value` refuses 200,000 bytes and more. The editor splits at 180,000.

The guide page `roblox/rojo` has the project file and the two commands. There is no template folder: the template is one project file, and a second copy of it would need its own check. `example.project.json` stays the working example.

### Live sync

Checked with `rojo serve` and the Rojo plugin 7.8.1 connected in Studio 0.751, with the project file of the guide and a second project without a `Compiled` entry:

| Change on disk | In the place |
| --- | --- |
| A saved edit to an ink file, with LF or with a byte order mark and CRLF | The `Value` of that source, with the bytes of the file, within about two seconds |
| A new ink file, a deleted ink file | A new `StringValue` in `Sources`, the value removed |
| `main.ink.json` rebuilt with the command line | `Compiled` |
| A file in Latin-1 | Nothing. The server logs "File was not valid UTF-8" and keeps running |

Rojo sends changes one way. A save from the editor writes normalised sources and the build into the place and leaves the files alone. The values stay until Rojo sends that file again: the next change of the file, or the next time the plugin connects, when Rojo sets every value it manages back to its file without a prompt. A `Compiled` that the editor wrote in a project whose project file has no `Compiled` entry is not managed by Rojo and stayed through a reconnect.

Three changes to the editor came out of this check.

The open project follows the place. Before, the editor read the stored project when it opened it and again only after Undo or Redo of one of its own recordings. A synced change left the open tabs and the preview on the old text, and the next save was refused with "The project changed in Studio. Reopen it before saving." `ProjectWatch` now watches the folder of the open project: the `Value` and `Name` of every descendant, added and removed descendants, the attributes and the ancestry of the folder. It combines changes for 0.1 s, waits while the widget is hidden or a save is running, and then calls `refreshProject`, the function that already handles Undo and Redo. So the rules are the same as for history: with no unsaved text the project is reloaded, unsaved text in files that did not change in the place is kept and the other files are updated, and when the same file changed in both the project is detached with "The saved project changed. Your files are still open as a draft." The watch also covers an edit of a source in Explorer or by another plugin.

A stored build that does not match the stored files is reported. A sync changes the sources and leaves `Compiled` as it was until the command line runs again, and the status read "Saved". `staleBuild` compares the stored JSON with the JSON that the editor compiled from the open files, when there is no unsaved text. If they differ, or the files no longer compile, the status is the existing text "Files saved. Game uses previous build." in the warning colour, and **Save project to place** writes the current build. No string was added. A project that an earlier compiler version built reads the same way if that version wrote different JSON for the same sources.

The build follows the files. With the two changes above, an author who edits in another editor saw the new text in the preview and a status that said the game still used the previous build, and had to run the command line or press **Save project to place** after every edit. The ink integration for Unity documents the same case as "compiled to a runnable story automatically by a Unity ScriptedImporter, whenever you create or edit one (or any file it INCLUDEs)" in its README. The editor now does this for the open project:

- When `refreshProject` finds that the stored sources or the main file changed and the project is still attached, it calls `buildStored`. That compiles the stored files (the build that the editor already has when there is no unsaved text, a separate compile of the stored revision when there is) and passes the JSON to `Storage.build`.
- `Storage.build` does to the build what `Storage.save` does and leaves the sources alone. With JSON it writes `Compiled` and clears `InkCompileFailed`. Without JSON, for files that do not compile, it keeps `Compiled` and sets `InkCompileFailed`, so `Stories.read` still returns the last build and `Stories.tryRead` reports `compileFailed`, the same as after a save with errors. One recording named `InkBuild` with the label "Update ink build". The stored sources keep the bytes that the sync tool wrote, so a file with CRLF is not rewritten in the place. It refuses a protected project and a revision that is no longer the stored one.
- Nothing is written when the stored build and mark already say the same, when the project was detached as a draft, or when the setting is off. With the setting off the status reads "Files saved. Game uses previous build." until the author saves.
- When Studio refuses a recording, the editor retries once a second while the same revision is open. Loading a project cancels a pending retry. An earlier implementation kept a boolean and could build the next project on the first retry.
- Opening a project writes nothing. A project without a build reads "Files saved. No playable build yet." until its files change or the author saves it.
- Undo of the build changes `Compiled` only. The sources are the same, so no new build follows and the status reads previous build.
- The last build is never cleared. A game that reads the project with `Stories.read` keeps running the last story that compiled while a file on disk has an error, which is what the runtime API documents ("Reads the last successful build, even after a failed edit").
- There is no separate build command. **Save project to place** writes the files and their build together with the setting on or off, so the editor itself never stores sources without their build.
- After a build the footer reads "Files changed outside the editor. Build updated." and the status returns to "Saved", or stays "Unsaved changes" when the editor has unsaved text.

The setting **Rebuild after outside changes** is in the settings dialog, on by default, stored with the sizes under `InkEditorSizesV1` as `build`. A stored table without the field reads as on. The reset button of the dialog resets the sizes only.

With a `Compiled` entry in the Rojo project file the build that the editor writes lasts until Rojo sends that file again. On a reconnect Rojo sets `Compiled` back to the file, the sources are unchanged after normalisation, no build follows and the status reads previous build until the command line runs. The guide says so.

The first attempts to connect the Rojo plugin ended with "Number of requests exceeded limit" before the first sync. The cause was in that Studio installation and not in Rojo or the project: another installed plugin posted to a local port where nothing listened, about 300 times a second (61,502 failed requests in the Studio log of that session), and Studio counts the requests of all plugins against one limit. With that plugin switched off in **Manage Plugins** the Rojo plugin connected at the first attempt.

## Other editors

Read from the documentation and the source of each tool on 19 December 2026, not run:

- Visual Studio Code keeps the line endings of an existing file and uses `files.eol` for a new one, by default CRLF on Windows and LF elsewhere. `files.encoding` is `utf8` by default. It detects a byte order mark, and it can save as UTF-8 with the mark, UTF-16 LE and UTF-16 BE.
- Zed has `line_ending`, by default `detect`: the existing line ending, otherwise LF on Unix and CRLF on Windows. Since 0.219.4 it opens and saves other encodings and keeps the one it detected.
- Git for Windows offers `core.autocrlf=true` as its default, which checks text files out with CRLF.

So a story edited on Windows can reach every entry above with CRLF, and one saved with a byte order mark or as UTF-16 by choice. All of those are accepted, except UTF-16 through Rojo, which Rojo refuses itself.

`.gitattributes` now sets `* text=auto eol=lf`. `example/Ferry.rbxl` is compared byte for byte with a fresh build, and Rojo copies `example/ferry.ink` into it unchanged, so a checkout with CRLF would build a different place. No tracked file had CRLF and none changed.

## Line breaks in the search fields

Both reference editors accept a line break in the search field. Visual Studio Code [inserts one with Ctrl+Enter](https://code.visualstudio.com/docs/editing/codebasics#_multiline-support-and-find-control-resizing) and grows the field. The search box of Inky is the Ace search box, whose fields are single-line.

- The query and the replacement can contain line breaks. A paste keeps them, with any line ending normalised.
- Enter keeps its meaning: next match in the query, Shift+Enter previous match, replace in the replacement field. Enter with Alt, Ctrl or Command adds a line break at the cursor and keeps the focus. In the replacement field Shift+Enter adds one too, after the owner's test: it had no meaning of its own there and ran the replacement. In the query it stays the previous match, as in Visual Studio Code and Zed. The owner decided this after trying a line break there.
- The owner saw an extra line in the query after Shift+Return. Studio input alone did not reproduce the extra character. The order of events on the physical keyboard is unknown. The editor handles both orders and the case where the key produces no character.
- Why Option and Command: on macOS the text field of Studio types a carriage return for Option+Return and Command+Return before it reports Enter. The plugin cannot stop the character. It can only decide what the Enter that follows means, and a replacement at that moment was the original fault. Control+Return on macOS reports Enter without a modifier (see the observations below), so the Ctrl+Enter of Visual Studio Code cannot be told apart from Enter there. The modifier check for Alt, Ctrl and Command covers platforms that report the modifier without typing the character. Windows is not checked.
- A field is as high as its text, up to five lines. With more lines it shows the five around the cursor. The search bar and the source below it follow the height.
- A match that spans rows is highlighted on each of its rows, including the end of a row it continues from.
- Find still takes over a selection of one line only.

## Implementation

`Commands.lined` wraps a field. It normalises the text on change, tracks the last cursor position, since Studio resets it when the focus leaves, and sets the height. A field with more than five lines is aligned to the top with a negative top padding of whole lines, which Studio clips to the field.

`core/SearchField` pairs one Enter report and one typed line break within 0.25 seconds. The native selection identifies a break typed over selected text, even across rows. `Editing.typedBreak` checks the text difference if Studio has already moved the caret. A different edit or leaving the field ends the pending press. This is a timing heuristic. A standalone line break and an unrelated Enter within the interval can be indistinguishable from one combined press.

If the character arrives first, the field holds the previous value and defers moving to a new search match. Shift+Enter in the query restores that value and moves back from the original match. If the key arrives first, it performs the action or inserts the break, and a matching character that follows is discarded. The field reads the live text on Enter even if the change signal has yet to run. It records each value before assigning it to the TextBox, so an immediate or deferred notification of that assignment needs no special handling.

`CodeView.paintMatches` draws one band per row of a match and starts one match earlier when that match reaches into the first visible row.

## Verification

Studio 0.751 on macOS, Edit mode, Dark theme, with the plugin modules mounted in a dock widget of a local test place.

Before the change, with real key presses and a real paste:

- Option+Return and Command+Return typed `\r` into the field. Control+Return reported Enter without a modifier. Shift+Return reported Shift. That last observation was made with Studio input. A physical Shift+Return types a line break as well, as the owner's later test showed.
- A pasted `\r\n` stayed in the replacement field and in the source. Replace All with it produced overlapping rows.
- Text copied from the source has `\n` line endings.

After the change, with text and keys sent as Studio input:

- A replacement and a query set to text with `\r\n` held `\n` only. Replace All gave aligned rows and one Undo restored the text.
- `\r` followed by Enter in the replacement field added a line break, replaced nothing and kept the focus, in the modules mounted in the test widget. Alt+Enter added a break at the cursor. Enter replaced the current match. Enter and Shift+Enter in the query moved between matches.
- A replacement of seven lines showed five and followed the cursor down. With one line the bar measured 38 and 73 as before.
- A query with a line break highlighted both rows of a match that was not the current one.
- In a local project with deferred signals, the installed build was tested with `The` at match 4/4. A carriage return at the start of the field followed by Shift+Enter gave 3/4. Shift+Enter followed by a carriage return gave 2/4. Both kept `The` and the caret at byte 1. Enter advanced to 3/4. The earlier implementation went from 4/4 to 1/4 because the temporary query matched a different row.
- In the replacement field, Shift+Enter alone and with a carriage return in either order added one line each. Alt+Enter added another. The source stayed at 273 bytes. A test on the build before the last caret correction also checked that Enter replaced one match with the multiline text.
- Only Studio input was used on these builds. The physical keyboard check remains open.

- `A\r\nB\rC` sent to the source arrived as three lines with the cursor after them.
- A saved source rewritten with a byte order mark and `\r\n` opened as clean text, compiled and showed as saved. A stored source in Latin-1 was refused with the UTF-8 message.

Encodings, with the nine files in the run folder: LF, CRLF, the UTF-8 mark with LF and with CRLF, UTF-16 LE and BE with the mark compile on the command line to the JSON of the official compiler for the LF file. Carriage returns only, UTF-16 without the mark and Latin-1 fail with exit code 1, the last two with the message about the encoding.

Rojo, in places built by `rojo build` and opened in Studio: the three layouts in the table, the save of the project without a build from the editor window, the large story, and the project file taken from the guide page.

Live sync, with the build installed as a local plugin and the Rojo plugin connected: the four rows of the table above. With the project open in the editor, an edit on disk changed the source, the preview and the file list without a reopen. Unsaved text in `main.ink` stayed, with its cursor, while `chapter.ink` changed on disk and was updated in the editor. An edit on disk to the file with unsaved text detached the project with the draft message and kept the text. After an edit without a new build the status read "Files saved. Game uses previous build.", and it read "Saved" again after the command line rebuilt `main.ink.json`, which also shows that the two builds are the same bytes. A save from the editor was kept until the plugin reconnected, and the editor followed that change too.

The search bar again on that build, with Alt held while a carriage return and Enter were sent together: the replacement field held one line break and the cursor after it, nothing was replaced and the focus stayed. Enter alone then replaced the current match with the two lines, Replace All replaced two matches, the rows stayed aligned, and two Undo steps restored the source.

The automatic build, with the 0.5.0 build installed as a local plugin and the Rojo plugin connected:

- An edit on disk to a file of the open project wrote a new `Compiled` within about three seconds, with the footer "Files changed outside the editor. Build updated." and the status "Saved". The sources in the place kept their byte order mark and CRLF.
- A project whose project file has no `Compiled` entry got its first build this way.
- A file with an unresolved divert on disk left `Compiled` as it was and set `InkCompileFailed`. The status read "Files saved. Game uses previous build." and the footer showed the error with its file and line. The corrected file cleared the mark.
- With unsaved text in `main.ink`, a change on disk to `chapter.ink` wrote a build that held the new text of the chapter and not the unsaved text. The status stayed "Unsaved changes".
- Undo of the build put the earlier `Compiled` back, no new build followed and the status read previous build.
- With the setting switched off, a change on disk reached the source and the preview, `Compiled` stayed and the status read previous build. The setting kept its value after the dialog was closed and reopened.
- During a playtest Studio accepted the recording, and the build was written to the place while the game ran. The running game keeps the story it started with.
- While another tool held a recording open for 2.5 s, the build stayed pending and was written after that recording ended.

All seven Studio suites passed on the 0.5.0 source in three fresh prepared places: CheckSave with 26 cases, among them the project written by a sync tool, the watch (combined changes, added, renamed and removed values, an attribute, a hidden widget, a busy editor, another folder, a stopped watch) and the build alone (sources unchanged, a stale revision refused, a failed build marked and cleared, a protected project refused), CheckConversion 3, CheckProjects 25, CheckLibraries 24, CheckSetup 15, CheckRemoval 14 and CheckLinks.

The installed candidate was also tested with deferred signals and live Rojo sync. An edit on disk updated both stored sources, the open editor and the build of the open project only. While another tool held a recording, the status reported the previous build. After a switch to a sources-only project during that recording, the retry wrote neither project.

Not exercised: Shift+Return, Option+Return and Command+Return on a physical keyboard with the change, a real paste with the change, Windows (which modifier Studio reports there and whether a key types a break), other locales, the Light theme, a draft with carriage returns, two-way sync in Rojo, a place in Team Create (two editors that both build after the same change), a compiled story above 200,000 bytes over live sync, the automatic build on a project inside a package, Visual Studio Code and Zed themselves, and a Store installation.
