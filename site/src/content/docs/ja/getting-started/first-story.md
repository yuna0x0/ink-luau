---
title: 最初のストーリー
description: ストーリーをコンパイルし、行を出力して、選択肢を選びます。
sidebar:
  order: 3
---

このプログラムは、ストーリーをコンパイルして最後までプレイします。選択肢は常に最初のものを選びます。

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- ソースが正しくない場合はエラーになります
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

出力は次のとおりです。

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

どのストーリーも、次のループでプレイします。

1. [`canContinue`](../../reference/story/#cancontinue) が true の間、[`Continue`](../../reference/story/#continue) は次の行を返します。行の末尾には改行が付きます。
2. 次に、[`currentChoices`](../../reference/story/#currentchoices) にプレイヤーの選択肢が入ります。選択肢がなければ、ストーリーは終わりです。
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) で選択肢を選ぶと、ストーリーを続けられます。

## コンパイルは一度だけ

通常、ゲームにはソースではなくコンパイル済みのストーリーを含めます。`story:ToJson()` はコンパイル済みのストーリーを返し、[`compile` コマンド](../../guides/command-line/)はそれをファイルに書き込みます。

```luau
local story = ink.Story.new(json)
```

次は、[ストーリーをゲームにつなぐ](../../guides/game/)方法、または [Roblox ゲーム](../../roblox/games/)でプレイヤーごとにストーリーを実行する方法をご覧ください。
