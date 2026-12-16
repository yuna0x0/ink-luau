---
title: Installation
description: Ajoutez ink-luau à un jeu Roblox ou à un projet Luau.
sidebar:
  order: 2
---

Le projet n’a pas encore de version publiée. Il s’installe donc à partir d’une copie du [dépôt](https://github.com/yuna0x0/ink-luau).

## Luau, Lune et autres

Copiez le dossier `src` dans votre projet et nommez-le `ink` :

```luau
local ink = require("./ink")
```

## Roblox

Les modèles sont construits avec [Rojo](https://rojo.space), que [Rokit](https://github.com/rojo-rbx/rokit) installe avec les autres outils du dépôt :

```sh
rokit install
```

| Modèle | Commande | Emplacement |
| --- | --- | --- |
| Module ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, avec le module ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | Le dossier Plugins local de Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Dans un projet Rojo, vous pouvez aussi faire pointer un `$path` vers le dossier `src`.

## roblox-ts

Voir [roblox-ts](../../roblox/roblox-ts/).
