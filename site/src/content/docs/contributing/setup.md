---
title: Setup and tests
description: Get the tools, run the tests and check a change.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) installs the tools at the versions in `rokit.toml`.

## Run the tests

The same tests run under three hosts:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Open `test.rbxl` in Roblox Studio, press Run and read the Output window.

| Test | How to run it |
| --- | --- |
| Server, clients and saves | Build `tests/multiplayer` as a place and `tests/multiplayer/plugin.project.json` as a local plugin, then open the place in Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` and `pnpm test:roblox-ts`, then run `build/ink-roblox-ts.rbxl` in Studio |
| Coverage | `lune run tools/lune/coverage` |

## Check a change

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

CI runs these checks, the tests under Lune and Luau, and the builds of all models and places. It does not run Roblox Studio, so say in a pull request what you checked there.

## GitHub release files

For shared releases after `v0.2.0`, verify all six files before publishing.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio ships separately. Get the CLI through pesde and the Ferry example from `main`.

## Conventions

- `modules/ink/src` uses only the Luau standard library.
- Behaviour follows the official compiler and runtime. If they differ from inkle's documentation, the program decides.
- If you change the public API, also change `modules/*/index.d.ts`. Every public member needs a comment, because the API reference is made from them.
- Read `agent/rules/sources.md` before you copy or port code from another project.
