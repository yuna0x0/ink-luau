---
title: Instalasi
description: Tambahkan ink-luau ke game Roblox atau ke proyek Luau.
sidebar:
  order: 2
---

Proyek ini belum memiliki rilis, jadi instalasinya dilakukan dari salinan [repositori](https://github.com/yuna0x0/ink-luau).

## Luau, Lune, dan lainnya

Salin folder `src` ke proyek Anda dan beri nama `ink`:

```luau
local ink = require("./ink")
```

## Roblox

Model di-build dengan [Rojo](https://rojo.space), yang diinstal oleh [Rokit](https://github.com/rojo-rbx/rokit) bersama alat lain dari repositori:

```sh
rokit install
```

| Model | Perintah | Lokasi |
| --- | --- | --- |
| Modul ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox, termasuk modul ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Plugin Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | Folder Plugins lokal Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Dalam proyek Rojo, Anda juga dapat mengarahkan sebuah `$path` ke folder `src`.

## roblox-ts

Lihat [roblox-ts](../../roblox/roblox-ts/).
