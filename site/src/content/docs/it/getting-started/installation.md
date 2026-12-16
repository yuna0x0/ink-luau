---
title: Installazione
description: Aggiungi ink-luau a un gioco Roblox o a un progetto Luau.
sidebar:
  order: 2
---

Per scrivere e provare storie in Studio, [installa l’editor](../../roblox/studio-plugin/#install) dal Roblox Creator Store o usa una copia locale. Per il compilatore, il runtime e i moduli di gioco, parti da una copia del [repository](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Compilatore e runtime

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

## Luau, Lune e altri

Copia la cartella `src` nel tuo progetto e chiamala `ink`:

```luau
local ink = require("./ink")
```

## Roblox

I modelli si creano con [Rojo](https://rojo.space), che [Rokit](https://github.com/rojo-rbx/rokit) installa insieme agli altri strumenti del repository:

```sh
rokit install
```

| Modello | Comando | Posizione |
| --- | --- | --- |
| Modulo ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, con il modulo ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin per Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | La cartella Plugins locale di Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

In un progetto Rojo puoi anche far puntare un `$path` alla cartella `src`.

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Vedi [roblox-ts](../../roblox/roblox-ts/).
