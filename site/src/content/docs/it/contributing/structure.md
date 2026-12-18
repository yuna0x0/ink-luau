---
title: Struttura
description: Dove si trovano le cose nel repository.
sidebar:
  order: 2
---

| Cartella | Contenuto |
| --- | --- |
| `modules/ink/src` | Il runtime, e il compilatore in `modules/ink/src/compiler` |
| `modules/roblox/src` | Il livello Roblox. `modules/roblox/src/core` non usa le API di Roblox |
| `modules/debugger` | Ispezionare le variabili in Studio |
| `modules/cli` | Compilare storie ed esportare traduzioni |
| `starter` | Modello di dialogo con NPC |
| `plugin` | Il plugin per Studio. `plugin/core` non usa le API di Studio |
| `example` | Il place di esempio |
| `place` | Le impostazioni comuni a tutti i place |
| `tests` | I test, con le storie e i risultati attesi |
| `tools` | I comandi Lune, il programma di riferimento in C# e altri script |
| `site` | Questo sito |
| `agent` | Le decisioni, le ricerche e l'avanzamento del progetto |

## Runtime e compilatore

`modules/ink/src/init.luau` esporta l'API pubblica.

| Modulo | Scopo |
| --- | --- |
| `Story` | Esegue il contenuto e offre i metodi pubblici |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | I progressi del giocatore |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | La storia compilata e il suo JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Gli operatori, i tipi di numero e i numeri casuali come in .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Le liste |
| `HostValues` | Converte i valori tra Luau e ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Leggono il sorgente ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Scrivono gli oggetti del runtime |

## Decisioni

`agent/decisions` contiene un documento numerato per ogni decisione importante, per esempio sull'API, i tipi di numero, l'editor e il livello Roblox. Quando una decisione cambia, si aggiunge un nuovo documento.
