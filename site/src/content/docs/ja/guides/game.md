---
title: ストーリーをゲームにつなぐ
description: ストーリーからゲームを呼び出し、ゲームからストーリーを読み取ったり変更したりします。
sidebar:
  order: 3
---

| 目的 | 使うもの |
| --- | --- |
| ストーリーからゲームを呼び出す | [外部関数](#external-functions) |
| 行の見せ方を指定する | [タグ](#tags) |
| 値を共有する | [変数](#variables) |
| ストーリーに問い合わせる | [ストーリーの関数](#functions-of-the-story) |

## 外部関数

ストーリーで関数を宣言します。同じ名前の ink の関数はフォールバックになり、プレビューのようにゲームがない環境で使われます。

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

最初の `Continue` の前に Luau の関数をバインドします。

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

関数は引数を直接受け取り、数値、テキスト、真偽値、リストを返せます。ストーリーはステップの途中なので、関数の中で yield しないでください。

### 副作用のない関数

ストーリーは、次のテキストが同じ行に続くかどうかを調べるため、表示する行より少し先まで実行されます。デフォルトでは、外部関数が先に呼び出されることはありません。値を返すだけの関数には、最後の引数に `true` を渡します。この場合、関数は早めに呼び出されたり、複数回呼び出されたりすることがあります。

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

ゲームを変更する関数には、必ずデフォルトを使ってください。

### フォールバック

バインドされていない関数すべてに ink の関数を使うには、`story.allowExternalFunctionFallbacks = true` を設定します。設定しない場合、足りない関数があると最初の `Continue` でエラーになります。

## タグ

`currentTags` には現在の行のタグ、`choice.tags` には選択肢のタグ、`globalTags` にはストーリーの先頭にあるタグが入ります。タグは、決まった形式のないテキストです。よく使われるのは、名前と値の組です。

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

`# mood: {mood}` のように、タグにはストーリーの値を含められます。

## 変数

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

設定や監視ができるのは、ストーリーが `VAR` または `LIST` で宣言した変数だけです。オブザーバーは `Continue` の後に、最後の値で 1 回呼び出されます。

## ストーリーの関数

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

これはストーリーの `=== function price(item)` を呼び出します。2 つ目の値は、関数が出力したテキストです。

## セキュリティ

- ストーリーが呼び出せるのは、ゲームがバインドした関数だけです。ランタイムは、ストーリーやセーブデータに含まれるコードを実行せず、グローバル変数を名前で検索することもありません。
- 永続的な影響がある関数では、ほかの入力と同じように引数を確認してください。
- マルチプレイヤーゲームでは、ストーリーをサーバーで実行してください。[Roblox ゲーム](../../roblox/games/)をご覧ください。
