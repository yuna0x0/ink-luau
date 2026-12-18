---
title: Preparación y pruebas
description: Obtén las herramientas, ejecuta las pruebas y comprueba un cambio.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) instala las herramientas en las versiones indicadas en `rokit.toml`.

## Ejecutar las pruebas

Las mismas pruebas se ejecutan en tres entornos:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Abre `test.rbxl` en Roblox Studio, presiona Run y lee la ventana Output.

| Prueba | Cómo ejecutarla |
| --- | --- |
| Servidor, clientes y partidas guardadas | Genera `tests/multiplayer` como place (lugar) y `tests/multiplayer/plugin.project.json` como plugin local, y después abre el place en Studio |
| Wally, pesde, npm | `python3 tools/check-packages.py` (Python 3.11+) |
| roblox-ts | `pnpm install --frozen-lockfile` y `pnpm test:roblox-ts`, y después ejecuta `build/ink-roblox-ts.rbxl` en Studio |
| Cobertura | `lune run tools/lune/coverage` |

## Comprobar un cambio

```sh
stylua --check modules tests tools/lune plugin example starter site/src
selene modules/ink/src tests tools/lune modules/cli/src plugin/core modules/roblox/src/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" --ignore "tests/registry/**" modules/ink/src tests plugin/core modules/roblox/src/core
```

La CI ejecuta estas comprobaciones, las pruebas con Lune y Luau, y la generación de todos los modelos y places. No ejecuta Roblox Studio, así que indica en el pull request qué comprobaste ahí.

## Archivos de las versiones de GitHub

Para las versiones conjuntas posteriores a `v0.2.0`, comprueba los seis archivos antes de publicar.

- `ink.rbxm`, `InkRoblox.rbxm`, `InkDebugger.rbxm`
- `LICENSE`, `THIRD-PARTY-NOTICES.md`, `SHA256SUMS`

InkStudio se distribuye por separado. La CLI está disponible en pesde y el ejemplo Ferry en `main`.

## Convenciones

- `modules/ink/src` solo usa la biblioteca estándar de Luau.
- El comportamiento sigue al compilador y al runtime oficiales. Si difieren de la documentación de inkle, decide el programa.
- Si cambias la API pública, cambia también `modules/*/index.d.ts`. Cada miembro público necesita un comentario, porque la referencia de la API se genera a partir de ellos.
- Lee `agent/rules/sources.md` antes de copiar o portar código de otro proyecto.
