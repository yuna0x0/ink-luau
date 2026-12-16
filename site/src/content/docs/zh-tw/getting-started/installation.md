---
title: 安裝
description: 將 ink-luau 加入 Roblox 遊戲或 Luau 專案。
sidebar:
  order: 2
---

這個專案尚未發佈任何版本，因此需要從[儲存庫](https://github.com/yuna0x0/ink-luau)的副本安裝。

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

請參閱 [roblox-ts](../../roblox/roblox-ts/)。
