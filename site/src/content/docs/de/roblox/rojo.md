---
title: Rojo und andere Editoren
description: Behalte ink-Dateien auf der Festplatte, bearbeite sie in einem anderen Editor und baue sie mit Rojo in einen Place.
sidebar:
  order: 6
---
Ein Projekt des Editors ist ein Ordner in `ServerStorage > InkStories`. Ein [Rojo](https://rojo.space)-Projekt kann denselben Ordner aus Dateien bauen, sodass du die Geschichte in einem anderen Editor schreiben kannst.

## Dateien

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Lege die ink-Dateien einer Geschichte in einen Ordner. `INCLUDE chapter.ink` findet eine Datei über ihren Namen.

Speichere die Dateien als UTF-8. Zeilenenden können LF oder CRLF sein, und eine Byte-Order-Mark (BOM) am Anfang wird akzeptiert. Rojo lehnt eine Textdatei in einer anderen Kodierung ab.

## Projektdatei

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

- `"suffix": ""` behält `.ink` im Namen jeder Datei. Ohne diese Angabe nennt Rojo die Objekte `main` und `chapter`, und der Editor kann das Projekt nicht öffnen.
- `InkMain` ist der Name der Hauptdatei.
- `Compiled` ist die Geschichte, die das Spiel ausführt. Ohne diesen Eintrag enthält der Place nur die ink-Dateien: Öffne das Projekt im Editor und wähle **Projekt im Place speichern**, um die Geschichte zu bauen.

## Bauen

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

Der erste Befehl ist unter [Kommandozeile](../../guides/command-line/) beschrieben. Führe beide nach einer Änderung an den Dateien erneut aus.

Eine Geschichte, die du im Editor in Studio speicherst, ändert den Place und nicht die Dateien.

## Live-Synchronisierung

```sh
rojo serve
```

Verbinde das Rojo-Plugin in Studio. Eine Änderung, die du in einer Datei speicherst, erreicht den Place, und ein im Editor geöffnetes Projekt folgt ihr. Text, den du im Editor nicht gespeichert hast, bleibt erhalten. Wenn sich dieselbe Datei im Editor und auf dem Datenträger geändert hat, behält der Editor deinen Text als lokalen Entwurf.

Solange das Projekt geöffnet ist, schreibt der Editor nach einer solchen Änderung auch einen neuen Stand in `Compiled`, als einen Schritt, den Studio rückgängig machen kann. Der Stand entsteht aus den gespeicherten Dateien. Ungespeicherter Text im Editor gehört nicht dazu. Dateien, die sich nicht kompilieren lassen, lassen den gespeicherten Stand unverändert. Um das abzuschalten, deaktiviere **Nach externen Änderungen neu bauen** in den Einstellungen des Editors.

Der Status **Gespeichert. Spiel nutzt alten Stand.** bedeutet, dass `Compiled` älter ist als die ink-Dateien. Führe den Kompilierbefehl erneut aus. Wenn die Projektdatei keinen Eintrag `Compiled` hat, wähle **Projekt im Place speichern**.

Wenn Rojo sich verbindet, überschreibt es mit den Dateien, was der Editor gespeichert hat. Nimm Änderungen, die du behalten willst, in den Dateien vor. Das gilt auch für `Compiled`, wenn die Projektdatei einen Eintrag dafür hat.
