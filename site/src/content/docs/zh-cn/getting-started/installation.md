---
title: 安装
description: 将 ink-luau 添加到 Roblox 游戏或 Luau 项目。
sidebar:
  order: 2
---

要在 Studio 中编写和预览故事，可以从 Roblox Creator Store 或本地文件[安装编辑器](../../roblox/studio-plugin/#install)。如需编译器、运行时和游戏模块，请先复制[仓库](https://github.com/yuna0x0/ink-luau)。

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## 编译器和运行时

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

## Luau、Lune 和其他环境

将文件夹 `src` 复制到你的项目中，并命名为 `ink`：

```luau
local ink = require("./ink")
```

## Roblox

模型使用 [Rojo](https://rojo.space) 构建。[Rokit](https://github.com/rojo-rbx/rokit) 会安装 Rojo 和仓库所需的其他工具：

```sh
rokit install
```

| 模型 | 命令 | 放置位置 |
| --- | --- | --- |
| ink 模块 | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox，包含 ink 模块 | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio 插件 | `rojo build plugin.project.json -o InkStudio.rbxm` | Studio 的本地 Plugins 文件夹 |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

在 Rojo 项目中，也可以将 `$path` 指向 `src` 文件夹。

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

参见 [roblox-ts](../../roblox/roblox-ts/)。
