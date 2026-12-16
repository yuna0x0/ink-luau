---
title: Instalación
description: Añade ink-luau a un juego de Roblox o a un proyecto de Luau.
sidebar:
  order: 2
---

Para escribir y probar historias en Studio, [instala el editor](../../roblox/studio-plugin/#install) desde Roblox Creator Store o usa una copia local. Para el compilador, el entorno de ejecución y los módulos del juego, empieza con una copia del [repositorio](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Compilador y entorno de ejecución

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.1.0"
```

```sh
wally install
```

[pesde](https://pesde.dev/packages/yuna0x0/ink)

```sh
pesde add yuna0x0/ink
pesde install
```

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

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Consulta [roblox-ts](../../roblox/roblox-ts/).
