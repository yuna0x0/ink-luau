---
title: Kurulum
description: ink-luau'yu bir Roblox oyununa veya Luau projesine ekleyin.
sidebar:
  order: 2
---

Projenin henüz yayımlanmış bir sürümü yoktur, bu nedenle [deponun](https://github.com/yuna0x0/ink-luau) bir kopyasından kurulur.

## Luau, Lune ve diğerleri

`src` klasörünü projenize kopyalayın ve adını `ink` yapın:

```luau
local ink = require("./ink")
```

## Roblox

Modeller [Rojo](https://rojo.space) ile oluşturulur. Rojo'yu, deponun diğer araçlarıyla birlikte [Rokit](https://github.com/rojo-rbx/rokit) kurar:

```sh
rokit install
```

| Model | Komut | Konum |
| --- | --- | --- |
| ink modülü | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| ink modülüyle birlikte InkRoblox | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio eklentisi | `rojo build plugin.project.json -o InkStudio.rbxm` | Studio'nun yerel Plugins klasörü |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Bir Rojo projesinde, `$path` ile doğrudan `src` klasörünü de gösterebilirsiniz.

## roblox-ts

Bkz. [roblox-ts](../../roblox/roblox-ts/).
