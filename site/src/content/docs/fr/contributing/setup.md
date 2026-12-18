---
title: Mise en place et tests
description: Installez les outils, exécutez les tests et vérifiez une modification.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) installe les outils dans les versions indiquées par `rokit.toml`.

## Exécuter les tests

Les mêmes tests s’exécutent dans trois environnements :

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Ouvrez `test.rbxl` dans Roblox Studio, cliquez sur Run et consultez la fenêtre Output.

| Test | Comment l’exécuter |
| --- | --- |
| Serveur, clients et sauvegardes | Construisez `tests/multiplayer` comme place et `tests/multiplayer/plugin.project.json` comme plugin local, puis ouvrez la place dans Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` et `pnpm test:roblox-ts`, puis exécutez `build/ink-roblox-ts.rbxl` dans Studio |
| Couverture | `lune run tools/lune/coverage` |

## Vérifier une modification

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

La CI exécute ces vérifications, les tests avec Lune et Luau, et la construction de tous les modèles et de toutes les places. Elle n’exécute pas Roblox Studio. Indiquez donc dans la pull request ce que vous y avez vérifié.

## Fichiers des versions GitHub

Pour les versions communes après `v0.2.0`, vérifiez les six fichiers avant publication.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio est distribué séparément. La CLI est disponible via pesde et l’exemple Ferry sur `main`.

## Conventions

- `modules/ink/src` utilise uniquement la bibliothèque standard de Luau.
- Le comportement suit celui du compilateur et du runtime officiels. S’ils diffèrent de la documentation d’inkle, c’est le programme qui fait foi.
- Si vous modifiez l’API publique, modifiez aussi `modules/*/index.d.ts`. Chaque membre public doit avoir un commentaire, car la référence de l’API est générée à partir de ces commentaires.
- Lisez `agent/rules/sources.md` avant de copier ou de porter du code d’un autre projet.
