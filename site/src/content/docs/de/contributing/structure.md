---
title: Struktur
description: Wo was im Repository liegt.
sidebar:
  order: 2
---

| Ordner | Inhalt |
| --- | --- |
| `modules/ink/src` | Die Runtime und, in `modules/ink/src/compiler`, der Compiler |
| `modules/roblox/src` | Die Roblox-Schicht. `modules/roblox/src/core` verwendet keine Roblox-APIs |
| `modules/debugger` | Variablen in Studio prüfen |
| `modules/cli` | Geschichten kompilieren und Übersetzungen exportieren |
| `starter` | Vorlage mit NPC und Dialog |
| `plugin` | Das Studio-Plugin. `plugin/core` verwendet keine Studio-APIs |
| `example` | Der Beispiel-Place |
| `place` | Die Einstellungen, die alle Places gemeinsam haben |
| `tests` | Tests, mit Geschichten und ihren erwarteten Ergebnissen |
| `tools` | Lune-Befehle, das Referenzprogramm in C# und andere Skripte |
| `site` | Diese Website |
| `agent` | Entscheidungen, Recherchen und Fortschritt des Projekts |

## Runtime und Compiler

`modules/ink/src/init.luau` exportiert die öffentliche API.

| Modul | Zweck |
| --- | --- |
| `Story` | Führt den Inhalt aus und stellt die öffentlichen Methoden bereit |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | Der Fortschritt des Spielers |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | Die kompilierte Geschichte und ihr JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Operatoren, Zahlentypen und Zufallszahlen wie in .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Listen |
| `HostValues` | Wandelt zwischen Luau-Werten und ink-Werten um |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Lesen den ink-Quelltext |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Schreiben die Runtime-Objekte |

## Entscheidungen

`agent/decisions` enthält für jede größere Entscheidung einen nummerierten Eintrag, zum Beispiel zur API, zu den Zahlentypen, zum Editor und zur Roblox-Schicht. Eine Entscheidung, die sich ändert, erhält einen neuen Eintrag.
