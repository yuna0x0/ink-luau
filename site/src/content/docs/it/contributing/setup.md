---
title: Configurazione e test
description: Installa gli strumenti, esegui i test e controlla una modifica.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) installa gli strumenti nelle versioni indicate in `rokit.toml`.

## Eseguire i test

Gli stessi test vengono eseguiti in tre ambienti:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Apri `test.rbxl` in Roblox Studio, premi Run e leggi la finestra Output.

| Test | Come eseguirlo |
| --- | --- |
| Server, client e salvataggi | Crea `tests/multiplayer` come place e `tests/multiplayer/plugin.project.json` come plugin locale, poi apri il place in Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` e `pnpm test:roblox-ts`, poi esegui `build/ink-roblox-ts.rbxl` in Studio |
| Copertura | `lune run tools/lune/coverage` |

## Controllare una modifica

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

La CI esegue questi controlli, i test con Lune e Luau, e la build di tutti i modelli e i place. Non esegue Roblox Studio, quindi indica nella pull request che cosa hai controllato lì.

## File delle release di GitHub

Per le release congiunte successive a `v0.2.0`, verifica tutti e sei i file prima della pubblicazione.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio viene distribuito separatamente. La CLI è disponibile tramite pesde e l’esempio Ferry su `main`.

## Convenzioni

- `modules/ink/src` usa solo la libreria standard di Luau.
- Il comportamento segue quello del compilatore e del runtime ufficiali. Se differiscono dalla documentazione di inkle, fa fede il programma.
- Se modifichi l'API pubblica, modifica anche `modules/*/index.d.ts`. Ogni membro pubblico deve avere un commento, perché il riferimento API è generato dai commenti.
- Leggi `agent/rules/sources.md` prima di copiare o portare codice da un altro progetto.
