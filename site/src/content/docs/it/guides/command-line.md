---
title: Riga di comando
description: Compila le storie e raccogli i testi da tradurre con Lune.
sidebar:
  order: 5
---

**Da un progetto Lune**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

Il repository contiene due comandi per [Lune](https://lune-org.github.io/docs). Eseguili nella cartella del repository dopo `rokit install`.

## compile

Compila un file ink in JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Opzione | Significato |
| --- | --- |
| `-o PATH` | Il file di output. Valore predefinito: il nome del file di input con l'aggiunta di `.json` |
| `-c`, `--count-all-visits` | Conta le visite a tutti i knot, gli stitch, le scelte e i gather |

`INCLUDE` è relativo alla cartella del file principale e non può uscirne.

I file sorgente sono in UTF-8. I fine riga possono essere LF o CRLF, e un byte order mark (BOM) all'inizio è accettato. Il compilatore legge anche i file UTF-16 e UTF-32 con byte order mark, inclusi quelli caricati con `INCLUDE`.

## strings

Raccoglie i testi di una storia compilata in una tabella per la localizzazione di Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Esegui di nuovo il comando dopo una modifica della storia: mantiene le traduzioni presenti nel file. Vedi [Traduzioni](../../roblox/translations/).
