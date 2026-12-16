---
title: Roblox ゲーム
description: プレイヤーごとにサーバーでストーリーを実行し、クライアントに表示します。
sidebar:
  order: 2
---

`InkRoblox` は、プレイヤーごとにサーバーでストーリーを実行します。クライアントは現在のターンの行と選択肢を受け取り、選んだ結果を送り返します。`rojo build roblox.project.json -o InkRoblox.rbxm` でモデルをビルドし、`ReplicatedStorage` に置いてください。

## サーバー

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Studio プラグインで保存したプロジェクト、またはコンパイル済みストーリーの JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- knot `captain` から始めます
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` はプレイヤーごとに実行されます。関数のバインドとオブザーバーの登録はここで行ってください。すべてのオプションは [API リファレンス](../../reference/server/#options)にあります。

## クライアント

```luau
local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)

local client
local view = DialogueView.new({
	parent = game:GetService("Players").LocalPlayer.PlayerGui,
	onChoose = function(index)
		client:Choose(index)
	end,
})
client = Client.new({
	onTurn = function(turn)
		view:Show(turn)
	end,
	onStop = function()
		view:Hide()
	end,
})
```

[`DialogueView`](../dialogue/) はサンプルのインターフェースです。独自のインターフェースを使う場合は、`turn.lines` と `turn.choices` をそこに表示してください。

## ターン

ターンとは、次の選択肢まで、またはコンテンツの終わりまでのすべての行です。会話は、選択肢のないターンで終わります。パスを指定せずに `server:Start` を呼び出すと、ストーリーは前回の位置から続きます。

ターンの間にストーリーを変更するには、`onTurn` などで `server:GetStory(player)` を使います。

```luau
server:GetStory(player).variablesState.trips = 3
```

## セーブデータ

各プレイヤーのストーリーを保存するには、データストアを渡します。

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

サーバーは、1 分ごと、プレイヤーの退出時、サーバーの終了時に保存します。プレイヤーがあるサーバーにいる間、ほかのサーバーは同じセーブデータを読み込めません。`server:Save(player)` はすぐに保存します。

## 制限とチェック

- コンパイル済みのストーリーと状態はサーバーに残ります。クライアントが送れるのは、ターンの番号と選択肢のインデックスだけです。送信は平均で 1 秒あたり最大 5 回で、短時間に続けて送れるのは 10 回までです。
- すべてのストーリーを合わせた処理時間は、1 フレームあたり最大で約 4 ミリ秒です。
- ターンは、処理時間が 2 秒に達するか、500 行に達すると停止します。その場合、ストーリーは直前のターンに戻り、`onError` が理由を受け取ります。
- プレイヤーが入力したテキストは、ストーリーがほかのプレイヤーに表示する前に、Roblox のテキストフィルターを通す必要があります。

## サンプル

サンプルのプレースには、2 人のキャラクター、ショップ、バックパックのアイテム、タイプ音、話者を追うカメラがあります。

```sh
rojo build example.project.json -o example.rbxl
```

Studio で開いて Play を押してください。スクリプトは [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example) フォルダにあります。
