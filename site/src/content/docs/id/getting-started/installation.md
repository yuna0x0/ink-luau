---
title: Instalasi
description: Tambahkan ink-luau ke game Roblox atau ke proyek Luau.
sidebar:
  order: 2
---

Untuk menulis dan mencoba cerita di Studio, [instal editor](../../roblox/studio-plugin/#install) dari Roblox Creator Store atau gunakan salinan lokal. Untuk kompilator, runtime, dan modul game, mulai dengan salinan [repositori](https://github.com/yuna0x0/ink-luau).

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Kompiler dan runtime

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

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Lihat [roblox-ts](../../roblox/roblox-ts/).
