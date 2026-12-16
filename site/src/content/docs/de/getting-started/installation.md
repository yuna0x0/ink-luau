---
title: Installation
description: Füge ink-luau zu einem Roblox-Spiel oder einem Luau-Projekt hinzu.
sidebar:
  order: 2
---

Um Geschichten in Studio zu schreiben und zu testen, [installiere den Editor](../../roblox/studio-plugin/#install) aus dem Roblox Creator Store oder verwende eine lokale Kopie. Für den Compiler, die Laufzeit und die Spielmodule benötigst du eine Kopie des [Repositorys](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Compiler und Laufzeit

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

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Siehe [roblox-ts](../../roblox/roblox-ts/).
