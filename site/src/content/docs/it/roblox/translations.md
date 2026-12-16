---
title: Traduzioni
description: Traduci righe e scelte con le tabelle di localizzazione di Roblox.
sidebar:
  order: 4
---

## Contrassegnare i testi

Assegna una chiave a una riga o a una scelta con il tag `loc`, e passa le sue variabili con `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Raccoglierli

[Compila la storia](../../guides/command-line/), poi crea una tabella:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Nella tabella una variabile è un `{name}`, e una traduzione può metterla in un altro punto della frase. Aggiungi una colonna per ogni lingua e importa il file come `LocalizationTable` in Studio. Esegui di nuovo il comando dopo una modifica della storia: mantiene le traduzioni.

## Mostrarli

Sul client, passa `translate` alla [finestra di dialogo](../dialogue/):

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

`getTranslator` usa la lingua del giocatore locale e attende il caricamento delle tabelle. Un testo senza una chiave o una traduzione viene mostrato così com'è nella storia.
