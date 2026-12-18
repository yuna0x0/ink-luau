---
title: Línea de comandos
description: Compila historias y extrae textos para traducirlos con Lune.
sidebar:
  order: 5
---

**Desde un proyecto de Lune**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

El repositorio tiene dos comandos para [Lune](https://lune-org.github.io/docs). Ejecútalos en la carpeta del repositorio después de `rokit install`.

## compile

Compila un archivo ink a JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Opción | Significado |
| --- | --- |
| `-o PATH` | El archivo de salida. Por defecto: el nombre del archivo de entrada con `.json` añadido |
| `-c`, `--count-all-visits` | Cuenta las visitas a todos los knots, stitches, opciones y gathers |

`INCLUDE` es relativo a la carpeta del archivo principal y no puede salir de ella.

## strings

Reúne los textos de una historia compilada en una tabla para la localización de Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Vuelve a ejecutarlo después de cambiar la historia: conserva las traducciones del archivo. Consulta [Traducciones](../../roblox/translations/).
