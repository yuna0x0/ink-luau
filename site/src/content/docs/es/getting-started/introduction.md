---
title: Introducción
description: Qué son ink e ink-luau, y qué necesitas para tu proyecto.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) es un lenguaje de scripting de inkle para historias con opciones. Una historia es un archivo de texto que también contiene sus ramas, variables y lógica:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau es un port del compilador y del runtime de ink a Luau, hecho por la comunidad. El juego le pide a la historia la siguiente línea y las opciones actuales, y decide cómo mostrarlas.

## Qué usar

| Quieres | Usa |
| --- | --- |
| Ejecutar una historia en cualquier programa de Luau | El [módulo ink](../../guides/play/) |
| Escribir historias en Roblox Studio | El [plugin de Studio](../../roblox/studio-plugin/) |
| Ejecutar conversaciones en un juego de Roblox | [InkRoblox](../../roblox/games/), que contiene el módulo ink |
| Escribir el juego en TypeScript | El [paquete de npm](../../roblox/roblox-ts/) |
| Compilar historias en la línea de comandos | Los [comandos de Lune](../../guides/command-line/) |

## Compatibilidad

- El port corresponde a ink 1.2.1 más un commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Se pueden cargar historias compiladas con inklecate o Inky si su formato es de la versión 18 a la 21.
- Las partidas guardadas usan el formato del runtime oficial, versión 10.
- El módulo ink solo usa la biblioteca estándar de Luau. Se prueba en Roblox Studio, en Lune y en la línea de comandos de Luau.

## Siguientes pasos

- [Instala](../installation/) la biblioteca y luego [crea una primera historia](../first-story/).
- ¿No conoces ink? Haz el [recorrido por ink](../tour/) o abre el [playground](../../playground/).
