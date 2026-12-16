---
title: Kurulum
description: ink-luau'yu bir Roblox oyununa veya Luau projesine ekleyin.
sidebar:
  order: 2
---

Studio’da hikâye yazmak ve önizlemek için [düzenleyiciyi yükleyin](../../roblox/studio-plugin/#install). Roblox Creator Store veya yerel bir dosya kullanabilirsiniz. Derleyici, çalışma zamanı ve oyun modülleri için [deponun](https://github.com/yuna0x0/ink-luau) bir kopyasıyla başlayın.

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## Derleyici ve çalışma zamanı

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

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

Bkz. [roblox-ts](../../roblox/roblox-ts/).
