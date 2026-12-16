---
title: Eine Geschichte kompilieren
description: Kompiliere ink-Quelltext, behandle Fehler und binde andere Dateien ein.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` gibt eine [`Story`](../../reference/story/) zurück, die sofort abgespielt werden kann. `ToJson` gibt die kompilierte Geschichte im Format des offiziellen Compilers zurück, sodass auch andere ink-Runtimes sie laden können.

Alle Optionen stehen in der [API-Referenz](../../reference/compiler/#compileroptions).

## Fehler und Warnungen

Ohne Handler wird ein Fehler im Quelltext als Luau-Fehler ausgelöst. Mit einem `errorHandler` gehen die Meldungen dorthin, und `Compile` gibt nach einem Fehler `nil` zurück:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

Der Schweregrad ist `"Error"`, `"Warning"` oder, bei einer Zeile mit `TODO:`, `"Author"`. Der Compiler hält beim ersten Fehler an.

## Andere Dateien einbinden

Die Bibliothek liest keine Dateien. Übergib für `INCLUDE` einen `fileHandler` mit zwei Methoden:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Macht aus dem Namen nach INCLUDE einen Pfad oder Schlüssel
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

Der [Befehl `compile`](../command-line/#compile) und das [Studio-Plugin](../../roblox/studio-plugin/) übernehmen das für dich.

## Alle Besuche zählen

Die kompilierte Geschichte zählt nur die Besuche von Knots und Stitches, deren Anzahl die Geschichte verwendet. Setze `countAllVisits = true`, wenn das Spiel die Anzahl mit [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring) liest.
