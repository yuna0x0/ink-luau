---
title: Instalación
description: Añade ink-luau a un juego de Roblox o a un proyecto de Luau.
sidebar:
  order: 2
---

El proyecto todavía no tiene ninguna versión publicada, por lo que se instala desde una copia del [repositorio](https://github.com/yuna0x0/ink-luau).

## Luau, Lune y otros

Copia la carpeta `src` en tu proyecto y llámala `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Los modelos se generan con [Rojo](https://rojo.space), que [Rokit](https://github.com/rojo-rbx/rokit) instala junto con las demás herramientas del repositorio:

```sh
rokit install
```

| Modelo | Comando | Ubicación |
| --- | --- | --- |
| Módulo ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, con el módulo ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin de Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | La carpeta local Plugins de Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

En un proyecto de Rojo, también puedes apuntar un `$path` a la carpeta `src`.

## roblox-ts

Consulta [roblox-ts](../../roblox/roblox-ts/).
