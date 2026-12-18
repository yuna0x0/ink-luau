---
title: Structure
description: Where things are in the repository.
sidebar:
  order: 2
---

| Folder | Contents |
| --- | --- |
| `modules/ink/src` | The runtime, and the compiler in `modules/ink/src/compiler` |
| `modules/roblox/src` | The Roblox layer. `modules/roblox/src/core` does not use Roblox APIs |
| `modules/debugger` | Inspect variables in Studio |
| `modules/cli` | Compile stories and export translations |
| `starter` | NPC and dialogue template |
| `plugin` | The Studio plugin. `plugin/core` does not use Studio APIs |
| `example` | The example place |
| `place` | The settings that all places share |
| `tests` | Tests, with stories and their expected results |
| `tools` | Lune commands, the reference program in C# and other scripts |
| `site` | This site |
| `agent` | Decisions, research and progress of the project |

## Runtime and compiler

`modules/ink/src/init.luau` exports the public API.

| Module | Purpose |
| --- | --- |
| `Story` | Runs the content and offers the public methods |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | The progress of the player |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | The compiled story and its JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Operators, number types and random numbers as in .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Lists |
| `HostValues` | Converts between Luau and ink values |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Read the ink source |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Write the runtime objects |

## Decisions

`agent/decisions` has a numbered record for each larger decision, such as the API, the number types, the editor and the Roblox layer. A decision that changes gets a new record.
