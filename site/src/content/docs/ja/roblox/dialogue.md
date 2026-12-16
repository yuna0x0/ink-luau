---
title: 会話ボックス
description: DialogueView でターンを表示し、サウンド、アニメーション、カメラを追加します。
sidebar:
  order: 3
---

`DialogueView` は、ターンの行を 1 行ずつ表示し、その後に選択肢を表示します。マウス、タッチ、キーボード、ゲームパッドで操作でき、スマートフォン、タブレット、パソコン、テレビの画面に対応します。モジュールをコピーし、ゲームに合わせて変更してください。

![Roblox のゲームでの船長との会話。選択肢が 3 つ表示されている](~/assets/screenshots/game.webp)

![スマートフォンでの同じ会話](~/assets/screenshots/game-phone.webp)

## 話者

タグを使うと、テキストの上に名前を表示できます。

```ink
The ferry leaves soon. # speaker: Captain
```

## サウンド、アニメーション、カメラ

`onLine` は、行が表示されるたびにその行とタグを受け取ります。`onType` は、1 文字ごとに呼び出されます。

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

プレイヤーが行を一気に表示させた場合、残りの文字では `onType` は呼び出されません。モーションの軽減が有効な場合もテキストが一度に表示されるため、呼び出されません。

## サーバーを使わない場合

このビューは `Server` と `Client` に依存しません。クライアントで実行するストーリーも、同じ形式のターンで行を表示できます。

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

プレイヤーは自分のクライアントの動作を変更できます。クライアントでストーリーを実行するのは、永続的な影響がない場合だけにしてください。

すべてのオプションとメソッドは [API リファレンス](../../reference/dialogue-view/)にあります。
