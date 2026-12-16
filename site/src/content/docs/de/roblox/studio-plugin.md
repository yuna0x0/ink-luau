---
title: Studio-Plugin
description: Schreibe ink-Geschichten in Roblox Studio, sieh sie in der Vorschau an und speichere sie.
sidebar:
  order: 1
---

## Installieren

1. Baue das Plugin mit `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Kopiere `InkStudio.rbxm` in den lokalen Plugins-Ordner von Studio und starte Studio neu.
3. Öffne im Bearbeitungsmodus **ink** in der Plugins-Symbolleiste.

## Eine Geschichte schreiben

- Probiere das Beispiel aus, klicke auf **Neu** für eine neue Geschichte oder klicke auf **Importieren**, um `.ink`-Dateien in UTF-8 auszuwählen. Wähle die Hauptdatei und alle eingebundenen Dateien zusammen aus. Dateinamen müssen über alle Ordner hinweg eindeutig sein.
- Das Plugin beginnt mit `main.ink`, wenn es diese Datei gibt, andernfalls mit der ersten Datei. Wähle einen Tab aus und klicke auf **Als Hauptdatei**, um das zu ändern.
- Die Tabs sind die geöffneten Dateien. **×** schließt einen Tab, und die Datei bleibt im Projekt. Die Listenschaltfläche vor den Tabs zeigt alle Dateien des Projekts. Öffne dort eine Datei oder klicke auf **Umbenennen** oder **Löschen**. Auch ein Doppelklick auf einen Tab benennt seine Datei um. Eine gelöschte Datei verschwindet beim Speichern aus dem Place.
- **+** fügt eine Datei hinzu, mit ihrer `INCLUDE`-Zeile in der Hauptdatei. Beim Umbenennen oder Löschen einer Datei ändern sich auch die Zeilen, die sie einbinden. Die Hauptdatei kann nicht gelöscht werden.
- Klicke auf einen Vorschlag, um ihn einzufügen, und auf eine Meldung am unteren Rand, um zu ihrer Zeile zu springen. Zeile und Spalte des Cursors stehen in der unteren Ecke.

## Vorschau

Die Vorschau wird nach einer Pause beim Tippen aktualisiert und behält die bisher getroffene Auswahl bei.

- **Spielen** wählt einen Knot oder Stitch, an dem begonnen wird.
- **Zurück** geht zu einer früheren Auswahl zurück.
- **Status** zeigt die Variablen an.

Die Vorschau hat keine Funktionen des Spiels. Eine `EXTERNAL`-Funktion verwendet ihren [Fallback in ink](../../guides/game/#external-functions).

## Speichern

Klicke auf **Speichern**, nachdem die Geschichte kompiliert wurde, und speichere dann den Place in Studio. Bis dahin sind Änderungen nur im Arbeitsspeicher. Dateien, die du importiert hast, ändern sich nicht.

Das Projekt liegt im Explorer unter `ServerStorage.InkStories`. Doppelklicke auf eine seiner Dateien, um sie im ink-Editor zu öffnen. Die Dateien sind ModuleScripts ohne Code. Deshalb kann Studio dich fragen, ob das Plugin Skripte hinzufügen darf. Um den Editor mit einer Taste zu öffnen, lege unter **File > Customize Shortcuts** eine für **ink-Editor öffnen** fest.

## Die Geschichte in einem Spiel verwenden

`Stories.read` gibt die kompilierte Geschichte eines Projekts zurück, für [`Server`](../games/) oder für `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Sprache

Das Plugin verwendet die Sprache von Studio (**File > Studio Settings**, **Language**): Deutsch, Englisch, Spanisch, Französisch, Indonesisch, Italienisch, Japanisch, Koreanisch, Polnisch, brasilianisches Portugiesisch, Thailändisch, Türkisch, Vietnamesisch sowie vereinfachtes und traditionelles Chinesisch. Bei anderen Sprachen wird Englisch angezeigt. Starte Studio nach einer Änderung neu. Die Meldungen des ink-Compilers sind auf Englisch.
