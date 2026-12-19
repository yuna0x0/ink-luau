---
title: Command line
description: Compile stories and collect texts for translation with Lune.
sidebar:
  order: 5
---

**From a Lune project**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

The repository has two commands for [Lune](https://lune-org.github.io/docs). Run them in the folder of the repository after `rokit install`.

## compile

Compiles an ink file to JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Option | Meaning |
| --- | --- |
| `-o PATH` | The output file. Default: the name of the input with `.json` added |
| `-c`, `--count-all-visits` | Count visits to all knots, stitches, choices and gathers |

`INCLUDE` is relative to the folder of the main file and cannot leave it.

Source files are UTF-8. Line endings can be LF or CRLF, and a byte order mark at the start is accepted. The compiler also reads UTF-16 and UTF-32 files with a byte order mark, including files loaded by `INCLUDE`.

## strings

Collects the texts of a compiled story in a table for Roblox's localisation.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Run it again after a change to the story: it keeps the translations in the file. See [Translations](../../roblox/translations/).
