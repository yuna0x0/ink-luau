---
title: 安装
description: 将 ink-luau 添加到 Roblox 游戏或 Luau 项目。
sidebar:
  order: 2
---

[与第一个 NPC 对话](../../roblox/studio-plugin/#talk-to-your-first-npc)

要在 Studio 中编写和预览故事，可以从 Roblox Creator Store 或本地文件[安装编辑器](../../roblox/studio-plugin/#install)。

- [ink 模块（ink.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox，包含 ink 模块（InkRoblox.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Studio 插件（InkStudio.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## 多人对话

选择一个包管理器。InkRoblox 会一并安装 ink。在项目文件中更改包版本。InkStudio 不会修改这些副本。

<details>
<summary>Wally</summary>

```toml
[dependencies]
InkRoblox = "yuna0x0/ink-roblox@0.2.2"
```

```sh
wally install
```

`Packages` → `ReplicatedStorage.Packages`

</details>

<details>
<summary>pesde</summary>

[Rojo](https://docs.pesde.dev/guides/roblox/) → `pesde init` → `roblox` → `pesde/scripts_rojo`

```sh
pesde add yuna0x0/ink_roblox --alias InkRoblox
pesde install
```

`roblox_packages` → `ReplicatedStorage.Packages`

</details>

[npm (roblox-ts)](../../roblox/roblox-ts/)

自己的脚本可按以下方式加载。入门模板使用 Studio 模型。

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Studio 调试器（可选）</summary>

将 InkDebugger 放在 ServerScriptService 下。请只使用测试数据。

**Studio**

[InkDebugger.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkDebugger.rbxm) → `ServerScriptService`

**Wally**

```toml
[server-dependencies]
InkDebugger = "yuna0x0/ink-debugger@0.2.2"
```

```sh
wally install
```

`ServerPackages` → `ServerScriptService.ServerPackages`

**pesde**

```sh
pesde add yuna0x0/ink_debugger --target roblox_server --alias InkDebugger
pesde install
```

`roblox_server_packages` → `ServerScriptService.ServerPackages`

```luau
if game:GetService("RunService"):IsStudio() then
    local scripts = game:GetService("ServerScriptService")
    local InkDebugger = require(scripts.ServerPackages.InkDebugger)
    InkDebugger.attach(server, "View")
end
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## 编译器和运行时

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.2.2"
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

将文件夹 `modules/ink/src` 复制到你的项目中，并命名为 `ink`：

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

在 Rojo 项目中，也可以将 `$path` 指向 `modules/ink/src` 文件夹。

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

参见 [roblox-ts](../../roblox/roblox-ts/)。
