---
title: インストール
description: ink-luau を Roblox ゲームまたは Luau プロジェクトに追加します。
sidebar:
  order: 2
---

このプロジェクトにはまだリリースがないため、[リポジトリ](https://github.com/yuna0x0/ink-luau)のコピーからインストールします。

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

[roblox-ts](../../roblox/roblox-ts/) をご覧ください。
