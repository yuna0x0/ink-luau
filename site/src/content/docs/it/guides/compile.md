---
title: Compilare una storia
description: Compila il sorgente ink, gestisci gli errori e includi altri file.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` restituisce una [`Story`](../../reference/story/) pronta da giocare. `ToJson` restituisce la storia compilata nel formato del compilatore ufficiale, così anche altri runtime ink possono caricarla.

Tutte le opzioni sono nel [riferimento API](../../reference/compiler/#compileroptions).

## Errori e avvisi

Senza un gestore, un errore nel sorgente viene generato come errore Luau. Con un `errorHandler`, i messaggi arrivano lì e `Compile` restituisce `nil` dopo un errore:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

La gravità è `"Error"`, `"Warning"`, oppure `"Author"` per una riga `TODO:`. Il compilatore si ferma al primo errore.

## Includere altri file

La libreria non legge file. Per `INCLUDE`, passa un `fileHandler` con due metodi:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Trasforma il nome dopo INCLUDE in un percorso o in una chiave
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

Il [comando `compile`](../command-line/#compile) e il [plugin per Studio](../../roblox/studio-plugin/) lo fanno al posto tuo.

## Contare tutte le visite

La storia compilata conta solo le visite ai knot e agli stitch di cui usa il conteggio. Imposta `countAllVisits = true` se il gioco legge i conteggi con [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
