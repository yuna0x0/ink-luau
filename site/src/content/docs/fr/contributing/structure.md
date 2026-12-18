---
title: Structure
description: Où se trouvent les éléments du dépôt.
sidebar:
  order: 2
---

| Dossier | Contenu |
| --- | --- |
| `modules/ink/src` | Le runtime, et le compilateur dans `modules/ink/src/compiler` |
| `modules/roblox/src` | La couche Roblox. `modules/roblox/src/core` n’utilise pas les API de Roblox |
| `modules/debugger` | Inspecter les variables dans Studio |
| `modules/cli` | Compiler les histoires et exporter les traductions |
| `starter` | Modèle de dialogue avec PNJ |
| `plugin` | Le plugin Studio. `plugin/core` n’utilise pas les API de Studio |
| `example` | La place d’exemple |
| `place` | Les paramètres communs à toutes les places |
| `tests` | Les tests, avec des histoires et leurs résultats attendus |
| `tools` | Les commandes Lune, le programme de référence en C# et d’autres scripts |
| `site` | Ce site |
| `agent` | Les décisions, les recherches et l’avancement du projet |

## Runtime et compilateur

`modules/ink/src/init.luau` exporte l’API publique.

| Module | Rôle |
| --- | --- |
| `Story` | Exécute le contenu et fournit les méthodes publiques |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | La progression du joueur |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | L’histoire compilée et son JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Les opérateurs, les types de nombres et les nombres aléatoires comme dans .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Les listes |
| `HostValues` | Convertit les valeurs entre Luau et ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Lisent la source ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Écrivent les objets du runtime |

## Décisions

`agent/decisions` contient un document numéroté pour chaque décision importante, par exemple sur l’API, les types de nombres, l’éditeur et la couche Roblox. Une décision qui change donne lieu à un nouveau document.
