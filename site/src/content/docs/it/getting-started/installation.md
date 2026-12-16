---
title: Installazione
description: Aggiungi ink-luau a un gioco Roblox o a un progetto Luau.
sidebar:
  order: 2
---

Il progetto non ha ancora una release, quindi si installa da una copia del [repository](https://github.com/yuna0x0/ink-luau).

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

Vedi [roblox-ts](../../roblox/roblox-ts/).
