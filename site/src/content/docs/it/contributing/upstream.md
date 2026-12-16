---
title: Confrontare con la versione ufficiale di ink
description: Come il porting viene testato rispetto al compilatore e al runtime di inkle.
sidebar:
  order: 3
---

Le storie in `tests/stories` sono state compilate ed eseguite dal programma C# ufficiale. I test confrontano il JSON compilato, il testo, i tag, le scelte, gli errori e i salvataggi di questo porting con i risultati di quel programma.

## Aggiungere una storia

1. Aggiungi a `tests/stories/cases` una cartella con un file `story.ink`, come le altre.
2. Metti una copia di [ink](https://github.com/inkle/ink) accanto a questo repository, al commit indicato in `agent/knowledge/upstream.md`.
3. Con l'SDK .NET 8 o versioni successive, rigenera i risultati attesi:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Esegui i test.

## Seguire una nuova versione di ink

`agent/knowledge/upstream.md` indica il commit di cui è stato fatto il porting e contiene i passaggi. In breve: leggi le modifiche di `ink-engine-runtime` e `compiler` a partire da quel commit, esegui il porting, aggiungi storie per il nuovo comportamento e rigenera i risultati.
