---
title: Estructura
description: Dónde está cada cosa en el repositorio.
sidebar:
  order: 2
---

| Carpeta | Contenido |
| --- | --- |
| `modules/ink/src` | El runtime, y el compilador en `modules/ink/src/compiler` |
| `modules/roblox/src` | La capa de Roblox. `modules/roblox/src/core` no usa las API de Roblox |
| `modules/debugger` | Inspeccionar variables en Studio |
| `modules/cli` | Compilar historias y exportar traducciones |
| `starter` | Plantilla de NPC y diálogo |
| `plugin` | El plugin de Studio. `plugin/core` no usa las API de Studio |
| `example` | El place (lugar) de ejemplo |
| `place` | Los ajustes que comparten todos los places |
| `tests` | Las pruebas, con historias y sus resultados esperados |
| `tools` | Los comandos de Lune, el programa de referencia en C# y otros scripts |
| `site` | Este sitio |
| `agent` | Las decisiones, la investigación y el progreso del proyecto |

## Runtime y compilador

`modules/ink/src/init.luau` exporta la API pública.

| Módulo | Función |
| --- | --- |
| `Story` | Ejecuta el contenido y ofrece los métodos públicos |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | El progreso del jugador |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | La historia compilada y su JSON |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Operadores, tipos de números y números aleatorios como en .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Listas |
| `HostValues` | Convierte entre valores de Luau y de ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Leen el código fuente de ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Escriben los objetos del runtime |

## Decisiones

`agent/decisions` tiene un registro numerado para cada decisión importante, como la API, los tipos de números, el editor y la capa de Roblox. Si una decisión cambia, se crea un registro nuevo.
