---
title: 安裝
description: 將 ink-luau 加入 Roblox 遊戲或 Luau 專案。
sidebar:
  order: 2
---

[與第一個 NPC 對話](../../roblox/studio-plugin/#talk-to-your-first-npc)

若要在 Studio 中撰寫和預覽故事，可以從 Roblox Creator Store 或本機檔案[安裝編輯器](../../roblox/studio-plugin/#install)。

- [ink 模組（ink.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox，包含 ink 模組（InkRoblox.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Studio 外掛程式（InkStudio.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.4/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## 多人對話

選擇一個套件管理員。InkRoblox 會一併安裝 ink。在專案檔案中變更套件版本。InkStudio 不會修改這些副本。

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

自己的指令碼可按以下方式載入。入門範本使用 Studio 模型。

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Studio 偵錯工具（選用）</summary>

將 InkDebugger 放在 ServerScriptService 下。請只使用測試資料。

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

## 編譯器與執行階段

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

## Luau、Lune 與其他環境

將資料夾 `modules/ink/src` 複製到你的專案中，並命名為 `ink`：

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

在 Rojo 專案中，也可以將 `$path` 指向 `modules/ink/src` 資料夾。

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

請參閱 [roblox-ts](../../roblox/roblox-ts/)。
