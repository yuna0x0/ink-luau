---
title: Konfiguracja i testy
description: Pobierz narzędzia, uruchom testy i sprawdź zmianę.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) instaluje narzędzia w wersjach podanych w `rokit.toml`.

## Uruchamianie testów

Te same testy działają w trzech środowiskach:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Otwórz `test.rbxl` w Roblox Studio, naciśnij Run i odczytaj wyniki w oknie Output.

| Test | Jak go uruchomić |
| --- | --- |
| Serwer, klienci i zapisy | Zbuduj `tests/multiplayer` jako miejsce, a `tests/multiplayer/plugin.project.json` jako lokalną wtyczkę, a potem otwórz miejsce w Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` i `pnpm test:roblox-ts`, a potem uruchom `build/ink-roblox-ts.rbxl` w Studio |
| Pokrycie kodu | `lune run tools/lune/coverage` |

## Sprawdzanie zmiany

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

CI uruchamia te kontrole, testy w Lune i Luau oraz buduje wszystkie modele i miejsca. Nie uruchamia Roblox Studio, więc napisz w pull requeście, co zostało tam sprawdzone.

## Pliki wydań na GitHubie

W przypadku wspólnych wydań po `v0.2.0` sprawdź wszystkie sześć plików przed publikacją.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio jest wydawane osobno. CLI można pobrać przez pesde, a przykład Ferry z gałęzi `main`.

## Konwencje

- `modules/ink/src` używa tylko biblioteki standardowej Luau.
- Działanie jest zgodne z oficjalnym kompilatorem i runtime'em. Jeśli różnią się one od dokumentacji inkle, rozstrzyga program.
- Jeśli zmieniasz publiczne API, zmień też `modules/*/index.d.ts`. Każdy publiczny element musi mieć komentarz, ponieważ z komentarzy powstaje dokumentacja API.
- Przeczytaj `agent/rules/sources.md`, zanim skopiujesz lub przeniesiesz kod z innego projektu.
