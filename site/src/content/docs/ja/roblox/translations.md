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

[The Last Ferry の翻訳テーブル](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv) には、15 言語の訳と、コインの枚数や乗船回数を表す引数が含まれています。

デモでは、操作の案内にも `ui.talk`、`ui.captain`、`ui.clerk` を使います。`DialogueView` の `translateSpeaker` オプションで、セリフの上にも同じ名前を表示します。アニメーションには元の `speaker` タグを使います。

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

Studio で **Test > Player Emulator** を開き、**Enable Test Profile** をオンにして **Locale** を設定してからテストを開始します。言語を変更したらテストを停止し、再度開始してください。
