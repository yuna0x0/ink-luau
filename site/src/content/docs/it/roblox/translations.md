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

La [tabella delle traduzioni di The Last Ferry](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv) include tutte le 15 lingue e gli argomenti per le monete e i viaggi.

La demo usa anche `ui.talk`, `ui.captain` e `ui.clerk` per i suggerimenti di interazione. Con `translateSpeaker`, `DialogueView` mostra gli stessi nomi sopra il dialogo e mantiene i tag `speaker` originali per le animazioni.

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

In Studio, apri **Test > Player Emulator**, attiva **Enable Test Profile** e scegli la lingua in **Locale** prima di avviare il test. Se cambi lingua, interrompi il test e riavvialo.
