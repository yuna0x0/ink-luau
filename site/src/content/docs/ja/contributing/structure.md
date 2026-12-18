---
title: 構成
description: リポジトリのどこに何があるかを説明します。
sidebar:
  order: 2
---

| フォルダ | 内容 |
| --- | --- |
| `modules/ink/src` | ランタイムと、`modules/ink/src/compiler` のコンパイラ |
| `modules/roblox/src` | Roblox レイヤー。`modules/roblox/src/core` は Roblox の API を使わない |
| `modules/debugger` | Studio で変数を確認 |
| `modules/cli` | 物語をコンパイルして翻訳を出力 |
| `starter` | NPC と会話のテンプレート |
| `plugin` | Studio プラグイン。`plugin/core` は Studio の API を使わない |
| `example` | サンプルのプレース |
| `place` | すべてのプレースに共通の設定 |
| `tests` | テストと、ストーリーおよびその期待される結果 |
| `tools` | Lune のコマンド、C# のリファレンスプログラム、その他のスクリプト |
| `site` | このサイト |
| `agent` | プロジェクトの決定事項、調査、進捗 |

## ランタイムとコンパイラ

`modules/ink/src/init.luau` は公開 API をエクスポートします。

| モジュール | 目的 |
| --- | --- |
| `Story` | コンテンツを実行し、公開メソッドを提供する |
| `StoryState`、`CallStack`、`VariablesState`、`StatePatch` | プレイヤーの進行状況 |
| `Objects`、`Path`、`Serialisation`、`SimpleJson` | コンパイル済みのストーリーとその JSON |
| `NativeFunctions`、`Numbers`、`SeededRandom` | 演算子、数値型、.NET と同じ乱数 |
| `InkList`、`ListDefinition`、`ListDefinitions` | リスト |
| `HostValues` | Luau の値と ink の値を相互に変換する |
| `compiler/Parser`、`compiler/Expression`、`compiler/Source` | ink ソースを読み取る |
| `compiler/Weave`、`compiler/Branches`、`compiler/Emitter` | ランタイムオブジェクトを書き出す |

## 決定事項

`agent/decisions` には、API、数値型、エディタ、Roblox レイヤーなど、大きな決定ごとに番号付きの記録があります。決定が変わった場合は、新しい記録を追加します。
