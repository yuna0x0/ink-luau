---
title: インストール
description: ink-luau を Roblox ゲームまたは Luau プロジェクトに追加します。
sidebar:
  order: 2
---

Studio でストーリーを書いて試すには、Roblox Creator Store またはローカルファイルから[エディターをインストール](../../roblox/studio-plugin/#install)します。コンパイラ、ランタイム、ゲーム用モジュールを使うには、[リポジトリ](https://github.com/yuna0x0/ink-luau)をコピーしてください。

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## コンパイラーとランタイム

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

## Luau、Lune など

`src` フォルダをプロジェクトにコピーし、名前を `ink` にします。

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

Rojo プロジェクトでは、`$path` で `src` フォルダを指定することもできます。

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

[roblox-ts](../../roblox/roblox-ts/) をご覧ください。
