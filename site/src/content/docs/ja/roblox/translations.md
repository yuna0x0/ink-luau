---
title: 翻訳
description: Roblox のローカライズテーブルを使って、行と選択肢を翻訳します。
sidebar:
  order: 4
---

## テキストに印を付ける

`loc` タグで行または選択肢にキーを付け、`arg` で変数を渡します。

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## テキストを集める

[ストーリーをコンパイル](../../guides/command-line/)してから、テーブルを書き出します。

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

変数はテーブルでは `{name}` の形になり、翻訳では文の中の別の場所に置けます。言語ごとに列を追加し、Studio でファイルを `LocalizationTable` としてインポートしてください。ストーリーを変更したら、コマンドをもう一度実行します。翻訳は保持されます。

## 翻訳を表示する

クライアントで、[会話ボックス](../dialogue/)に `translate` を渡します。

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` はローカルプレイヤーの言語を使い、テーブルが読み込まれるまで待ちます。キーまたは翻訳がないテキストは、ストーリーのとおりに表示されます。
