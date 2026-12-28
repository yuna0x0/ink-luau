---
title: インストール
description: ink-luau を Roblox ゲームまたは Luau プロジェクトに追加します。
sidebar:
  order: 2
---

[最初の NPC と話してみよう](../../roblox/studio-plugin/#talk-to-your-first-npc)

Studio でストーリーを書いて試すには、Roblox Creator Store またはローカルファイルから[エディターをインストール](../../roblox/studio-plugin/#install)します。

- [ink モジュール（ink.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox（ink モジュールを含む）（InkRoblox.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Studio プラグイン（InkStudio.rbxm）](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## マルチプレイの会話

パッケージマネージャーを 1 つ選びます。InkRoblox と一緒に ink がインストールされます。バージョンはプロジェクトファイルで変更します。InkStudio はこれらのパッケージを変更しません。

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

自作のスクリプトでは次のように読み込みます。スターターは Studio モデルを使います。

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Studio デバッガー（任意）</summary>

InkDebugger は ServerScriptService の下に置き、テスト用データだけを使ってください。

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

## コンパイラーとランタイム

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

## Luau、Lune など

`modules/ink/src` フォルダをプロジェクトにコピーし、名前を `ink` にします。

```luau
local ink = require("./ink")
```

## Roblox

モデルは [Rojo](https://rojo.space) でビルドします。Rojo は、リポジトリのほかのツールと一緒に [Rokit](https://github.com/rojo-rbx/rokit) でインストールします。

```sh
rokit install
```

| モデル | コマンド | 置き場所 |
| --- | --- | --- |
| ink モジュール | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox（ink モジュールを含む） | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio プラグイン | `rojo build plugin.project.json -o InkStudio.rbxm` | Studio のローカルの Plugins フォルダ |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Rojo プロジェクトでは、`$path` で `modules/ink/src` フォルダを指定することもできます。

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

[roblox-ts](../../roblox/roblox-ts/) をご覧ください。
