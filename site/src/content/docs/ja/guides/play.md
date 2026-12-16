---
title: ストーリーをプレイする
description: 行と選択肢を読み取り、進行状況を保存して、ゲームの応答性を保ちます。
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

名前は C# ランタイムと同じなので、inkle の [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) も参考になります。

## C# との違い

- 最初の選択肢のインデックスは 1 です。セーブデータでは C# の番号を使うため、どちらでも読み込めます。
- `onError` などのイベントは、関数を 1 つ保持するフィールドです。
- Luau の整数値は ink の整数になります。[数値とリスト](../values/)をご覧ください。
- `EvaluateFunction` は、結果と出力されたテキストを返します。

## エラーを処理する

ストーリーのエラーと警告を受け取るには、`onError` を設定します。設定しない場合、`Continue` は Luau のエラーを発生させます。

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

`"Error"` の後は、ストーリーの現在の flow が停止します。`"Warning"` の後は、そのまま続きます。

## knot から始める

`ChoosePathString` は、指定した knot または stitch に移動します。残りの引数は、そのパラメーターに渡されます。

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## 保存と読み込み

`story.state` はプレイヤーの進行状況です。

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

セーブデータには、変数、訪問回数、flow、現在の選択肢が入りますが、ストーリー自体は入りません。無効なセーブデータを読み込むとエラーになり、状態は元のまま残ります。

:::caution
読み込むのは、自分のストレージから取得したセーブデータだけにしてください。セーブデータは、ストーリーのどの変数でも変更できます。
:::

## 時間を制限する

ストーリーには、長い計算や終わらないループが含まれることがあります。`ContinueAsync` は、指定したミリ秒が過ぎると停止し、次の呼び出しで同じ行の続きから再開します。

```luau
-- フレームごとに 1 回
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

行が完成するまで、`canContinue` は true のままです。

## flow

flow は、同じストーリーの中にある別々の位置です。変数は共有されます。たとえば、2 つの会話を同時に進められます。

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
