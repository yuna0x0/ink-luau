---
title: Installation
description: Add ink-luau to a Roblox game or to a Luau project.
sidebar:
  order: 2
---

The project has no release yet, so it is installed from a copy of the [repository](https://github.com/yuna0x0/ink-luau).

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

See [roblox-ts](../../roblox/roblox-ts/).
