---
title: Einrichtung und Tests
description: Hole dir die Werkzeuge, führe die Tests aus und prüfe eine Änderung.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) installiert die Werkzeuge in den Versionen, die in `rokit.toml` stehen.

## Die Tests ausführen

Dieselben Tests laufen in drei Umgebungen:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Öffne `test.rbxl` in Roblox Studio, drücke Run und lies das Output-Fenster.

| Test | So führst du ihn aus |
| --- | --- |
| Server, Clients und Spielstände | Baue `tests/multiplayer` als Place und `tests/multiplayer/plugin.project.json` als lokales Plugin und öffne dann den Place in Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` und `pnpm test:roblox-ts`, danach `build/ink-roblox-ts.rbxl` in Studio ausführen |
| Testabdeckung | `lune run tools/lune/coverage` |

## Eine Änderung prüfen

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

Die CI führt diese Prüfungen, die Tests unter Lune und Luau und die Builds aller Modelle und Places aus. Roblox Studio führt sie nicht aus. Gib deshalb in einem Pull Request an, was du dort geprüft hast.

## Dateien für GitHub-Releases

Prüfe bei gemeinsamen Releases nach `v0.2.0` vor der Veröffentlichung alle sechs Dateien.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio erscheint separat. Die CLI ist über pesde erhältlich, das Ferry-Beispiel auf `main`.

## Konventionen

- `modules/ink/src` verwendet nur die Standardbibliothek von Luau.
- Das Verhalten folgt dem offiziellen Compiler und der offiziellen Runtime. Wenn sie von der Dokumentation von inkle abweichen, ist das Programm maßgeblich.
- Wenn du die öffentliche API änderst, ändere auch `modules/*/index.d.ts`. Jedes öffentliche Element braucht einen Kommentar, weil die API-Referenz daraus erzeugt wird.
- Lies `agent/rules/sources.md`, bevor du Code aus einem anderen Projekt kopierst oder portierst.
