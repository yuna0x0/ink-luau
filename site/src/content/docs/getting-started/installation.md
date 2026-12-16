---
title: Installation
description: Add ink-luau to a Roblox game or to a Luau project.
sidebar:
  order: 2
---

To write and preview stories in Studio, [install the editor](../../roblox/studio-plugin/#install) from the Roblox Creator Store or use a local copy. For the compiler, runtime and game modules, start with a copy of the [repository](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Compiler and runtime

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

## Luau, Lune and others

Copy the folder `src` into your project and name it `ink`:

```luau
local ink = require("./ink")
```

## Roblox

The models are built with [Rojo](https://rojo.space), which [Rokit](https://github.com/rojo-rbx/rokit) installs with the other tools of the repository:

```sh
rokit install
```

| Model | Command | Place |
| --- | --- | --- |
| ink module | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, with the ink module | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio plugin | `rojo build plugin.project.json -o InkStudio.rbxm` | The local Plugins folder of Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

In a Rojo project, you can also point a `$path` at the `src` folder.

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

See [roblox-ts](../../roblox/roblox-ts/).
