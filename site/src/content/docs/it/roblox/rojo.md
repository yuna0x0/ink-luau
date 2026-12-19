---
title: Rojo e altri editor
description: Tieni i file ink su disco, modificali in un altro editor e costruiscili in un place con Rojo.
sidebar:
  order: 6
---
Un progetto dell'editor è una cartella in `ServerStorage > InkStories`. Un progetto [Rojo](https://rojo.space) può costruire la stessa cartella a partire da file, così puoi scrivere la storia in un altro editor.

## File

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Tieni i file ink di una storia in un'unica cartella. `INCLUDE chapter.ink` trova un file in base al nome.

Salva i file in UTF-8. I fine riga possono essere LF o CRLF, e un byte order mark (BOM) all'inizio è accettato. Rojo rifiuta un file di testo in un'altra codifica.

## File di progetto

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

- `"suffix": ""` mantiene `.ink` nel nome di ogni file. Senza, Rojo chiama gli oggetti `main` e `chapter`, e l'editor non può aprire il progetto.
- `InkMain` è il nome del file principale.
- `Compiled` è la storia che il gioco esegue. Senza questa voce il place contiene solo i file ink: apri il progetto nell'editor e scegli **Salva progetto nel place** per costruire la storia.

## Costruzione

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

Il primo comando è descritto in [Riga di comando](../../guides/command-line/). Esegui di nuovo entrambi dopo una modifica ai file.

Una storia salvata dall'editor in Studio modifica il place e non i file.

## Sincronizzazione in tempo reale

```sh
rojo serve
```

Collega il plugin Rojo in Studio. Una modifica salvata in un file arriva nel place, e un progetto aperto nell'editor la segue. Il testo che non hai salvato nell'editor resta. Se lo stesso file è cambiato nell'editor e sul disco, l'editor conserva il tuo testo come bozza locale.

Finché il progetto è aperto, l'editor scrive anche una nuova versione in `Compiled` dopo una modifica di questo tipo, come un passaggio che Studio può annullare. La versione viene creata dai file salvati. Il testo non salvato nell'editor non ne fa parte. I file che non si compilano lasciano la versione salvata così com'è. Per disattivarlo, deseleziona **Ricostruisci dopo modifiche esterne** nelle impostazioni dell'editor.

Lo stato **Salvato. Il gioco usa la versione precedente.** indica che `Compiled` è più vecchio dei file ink. Esegui di nuovo il comando di compilazione. Se il file di progetto non ha la voce `Compiled`, scegli **Salva progetto nel place**.

Quando Rojo si collega, scrive i file sopra ciò che l'editor ha salvato. Fai nei file le modifiche che vuoi conservare. Questo include `Compiled` quando il file di progetto ha una voce per esso.
