---
title: 概要
description: ink と ink-luau の概要と、プロジェクトに必要なものを説明します。
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) は、選択肢のあるストーリーを書くための inkle のスクリプト言語です。ストーリーは 1 つのテキストファイルで、分岐、変数、ロジックも含みます。

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau は、ink のコンパイラとランタイムをコミュニティが Luau に移植したものです。ゲームはストーリーから次の行と現在の選択肢を受け取り、その表示方法を決めます。

## 使うもの

| 目的 | 使うもの |
| --- | --- |
| Luau プログラムでストーリーをプレイする | [ink モジュール](../../guides/play/) |
| Roblox Studio でストーリーを書く | [Studio プラグイン](../../roblox/studio-plugin/) |
| Roblox ゲームで会話を実行する | [InkRoblox](../../roblox/games/)（ink モジュールを含む） |
| TypeScript でゲームを書く | [npm パッケージ](../../roblox/roblox-ts/) |
| コマンドラインでストーリーをコンパイルする | [Lune のコマンド](../../guides/command-line/) |

## 互換性

- この移植版は、ink 1.2.1 にコミットを 1 つ（[`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)）加えたものに準拠しています。
- inklecate や Inky でコンパイルしたストーリーは、形式のバージョンが 18 から 21 であれば読み込めます。
- セーブデータには、公式ランタイムの形式のバージョン 10 を使います。
- ink モジュールは Luau の標準ライブラリだけを使います。Roblox Studio、Lune、Luau のコマンドラインでテストしています。

## 次のステップ

- ライブラリを[インストール](../installation/)してから、[最初のストーリーを作ります](../first-story/)。
- ink が初めての場合は、[ink ツアー](../tour/)に進むか、[プレイグラウンド](../../playground/)を開いてください。
