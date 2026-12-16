---
title: 安裝
description: 將 ink-luau 加入 Roblox 遊戲或 Luau 專案。
sidebar:
  order: 2
---

若要在 Studio 中撰寫和預覽故事，可以從 Roblox Creator Store 或本機檔案[安裝編輯器](../../roblox/studio-plugin/#install)。如需編譯器、執行環境和遊戲模組，請先複製[儲存庫](https://github.com/yuna0x0/ink-luau)。

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## 編譯器與執行階段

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

## Luau、Lune 與其他環境

將資料夾 `src` 複製到你的專案中，並命名為 `ink`：

```luau
local ink = require("./ink")
```

## Roblox

模型使用 [Rojo](https://rojo.space) 建置。[Rokit](https://github.com/rojo-rbx/rokit) 會安裝 Rojo 與儲存庫所需的其他工具：

```sh
rokit install
```

| 模型 | 指令 | 放置位置 |
| --- | --- | --- |
| ink 模組 | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox，包含 ink 模組 | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio 外掛程式 | `rojo build plugin.project.json -o InkStudio.rbxm` | Studio 的本機 Plugins 資料夾 |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

在 Rojo 專案中，也可以將 `$path` 指向 `src` 資料夾。

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

請參閱 [roblox-ts](../../roblox/roblox-ts/)。
