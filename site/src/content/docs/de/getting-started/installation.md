---
title: Installation
description: Füge ink-luau zu einem Roblox-Spiel oder einem Luau-Projekt hinzu.
sidebar:
  order: 2
---

Das Projekt hat noch keinen Release. Es wird deshalb aus einer Kopie des [Repositorys](https://github.com/yuna0x0/ink-luau) installiert.

## Luau, Lune und andere

Kopiere den Ordner `src` in dein Projekt und nenne ihn `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Die Modelle werden mit [Rojo](https://rojo.space) gebaut. [Rokit](https://github.com/rojo-rbx/rokit) installiert es zusammen mit den anderen Werkzeugen des Repositorys:

```sh
rokit install
```

| Modell | Befehl | Ort |
| --- | --- | --- |
| ink-Modul | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, mit dem ink-Modul | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio-Plugin | `rojo build plugin.project.json -o InkStudio.rbxm` | Der lokale Plugins-Ordner von Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

In einem Rojo-Projekt kannst du auch einen `$path` auf den Ordner `src` zeigen lassen.

## roblox-ts

Siehe [roblox-ts](../../roblox/roblox-ts/).
