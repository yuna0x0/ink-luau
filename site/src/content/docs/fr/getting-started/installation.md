---
title: Installation
description: Ajoutez ink-luau à un jeu Roblox ou à un projet Luau.
sidebar:
  order: 2
---

Pour écrire et tester des histoires dans Studio, [installez l’éditeur](../../roblox/studio-plugin/#install) depuis le Roblox Creator Store ou utilisez une copie locale. Pour le compilateur, le moteur d’exécution et les modules du jeu, partez d’une copie du [dépôt](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Compilateur et moteur d’exécution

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

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Voir [roblox-ts](../../roblox/roblox-ts/).
