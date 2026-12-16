---
title: Struktura
description: Co gdzie się znajduje w repozytorium.
sidebar:
  order: 2
---

| Folder | Zawartość |
| --- | --- |
| `src` | Runtime oraz kompilator w `src/compiler` |
| `roblox` | Warstwa Roblox. `roblox/core` nie używa API Roblox |
| `plugin` | Wtyczka do Studio. `plugin/core` nie używa API Studio |
| `example` | Przykładowe miejsce |
| `place` | Ustawienia wspólne dla wszystkich miejsc |
| `tests` | Testy z historiami i ich oczekiwanymi wynikami |
| `tools` | Polecenia Lune, program referencyjny w C# i inne skrypty |
| `site` | Ta witryna |
| `agent` | Decyzje, badania i postęp projektu |

## Runtime i kompilator

`src/init.luau` eksportuje publiczne API.

| Moduł | Przeznaczenie |
| --- | --- |
| `Story` | Wykonuje treść i udostępnia publiczne metody |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | Postęp gracza |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | Skompilowana historia i jej JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Operatory, typy liczb i liczby losowe takie jak w .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Listy |
| `HostValues` | Konwertuje wartości między Luau a ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Odczytują źródło ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Zapisują obiekty runtime'u |

## Decyzje

`agent/decisions` zawiera numerowany wpis dla każdej większej decyzji, na przykład o API, typach liczb, edytorze i warstwie Roblox. Decyzja, która się zmienia, otrzymuje nowy wpis.
