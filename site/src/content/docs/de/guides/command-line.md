---
title: Kommandozeile
description: Kompiliere Geschichten und sammle Texte für die Übersetzung mit Lune.
sidebar:
  order: 5
---

**In einem Lune-Projekt**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

Das Repository enthält zwei Befehle für [Lune](https://lune-org.github.io/docs). Führe sie nach `rokit install` im Ordner des Repositorys aus.

## compile

Kompiliert eine ink-Datei zu JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Option | Bedeutung |
| --- | --- |
| `-o PATH` | Die Ausgabedatei. Standard: der Name der Eingabedatei mit angehängtem `.json` |
| `-c`, `--count-all-visits` | Zählt die Besuche aller Knots, Stitches, Auswahlmöglichkeiten und Gathers |

`INCLUDE` ist relativ zum Ordner der Hauptdatei und kann ihn nicht verlassen.

Quelldateien sind UTF-8. Zeilenenden können LF oder CRLF sein, und eine Byte-Order-Mark (BOM) am Anfang wird akzeptiert. Der Compiler liest auch UTF-16- und UTF-32-Dateien mit Byte-Order-Mark, einschließlich der mit `INCLUDE` geladenen Dateien.

## strings

Sammelt die Texte einer kompilierten Geschichte in einer Tabelle für die Lokalisierung von Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Führe den Befehl nach einer Änderung an der Geschichte erneut aus: Er behält die Übersetzungen in der Datei bei. Siehe [Übersetzungen](../../roblox/translations/).
