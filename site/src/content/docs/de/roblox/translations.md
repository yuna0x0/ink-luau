---
title: Übersetzungen
description: Übersetze Zeilen und Auswahlmöglichkeiten mit den Lokalisierungstabellen von Roblox.
sidebar:
  order: 4
---

## Die Texte markieren

Gib einer Zeile oder einer Auswahlmöglichkeit mit dem Tag `loc` einen Schlüssel und übergib ihre Variablen mit `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Die Texte sammeln

[Kompiliere die Geschichte](../../guides/command-line/) und schreibe dann eine Tabelle:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Eine Variable ist in der Tabelle ein `{name}`, und eine Übersetzung kann sie an eine andere Stelle im Satz setzen. Füge für jede Sprache eine Spalte hinzu und importiere die Datei als `LocalizationTable` in Studio. Führe den Befehl nach einer Änderung an der Geschichte erneut aus: Er behält die Übersetzungen bei.

Die [Übersetzungstabelle für The Last Ferry](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv) enthält alle 15 Sprachen und die Argumente für Münzen und Fahrten.

Für die Interaktionshinweise verwendet die Demo zusätzlich `ui.talk`, `ui.captain` und `ui.clerk`. Mit `translateSpeaker` zeigt `DialogueView` dieselben Namen über dem Dialog an. Die `speaker`-Tags für die Animationen bleiben erhalten.

## Die Texte anzeigen

Übergib auf dem Client `translate` an die [Dialogbox](../dialogue/):

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` verwendet die Sprache des lokalen Spielers und wartet, bis die Tabellen geladen sind. Ein Text ohne Schlüssel oder Übersetzung wird so angezeigt, wie er in der Geschichte steht.

Öffne in Studio **Test > Player Emulator**, aktiviere **Enable Test Profile** und wähle unter **Locale** die Sprache aus. Starte den Spieltest nach jedem Sprachwechsel neu.
