---
title: Roblox 遊戲
description: 在伺服器上為每位玩家執行故事，並在用戶端顯示。
sidebar:
  order: 2
---

`InkRoblox` 會在伺服器上為每位玩家執行故事。用戶端會收到目前回合的文字與選項，再傳回一個選擇。請使用 `rojo build roblox.project.json -o InkRoblox.rbxm` 建置模型，並放入 `ReplicatedStorage`。

## 伺服器

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Studio 外掛程式儲存的專案，或任何已編譯故事的 JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- 從 knot `captain` 開始
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` 會為每位玩家執行。請在這裡綁定函式與觀察函式。所有選項都列在 [API 參考](../../reference/server/#options)中。

## 用戶端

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

[`DialogueView`](../dialogue/) 是範例介面。若要使用自己的介面，請在其中顯示 `turn.lines` 與 `turn.choices`。

## 回合

一個回合包含到下一組選項為止的所有文字。如果後面沒有選項，則到內容結束為止。對話會以沒有選項的回合結束。呼叫 `server:Start` 時若未指定路徑，故事會從先前的位置繼續。

若要在回合之間變更故事，請使用 `server:GetStory(player)`，例如在 `onTurn` 中：

```luau
server:GetStory(player).variablesState.trips = 3
```

## 存檔

傳入資料儲存區（data store），即可保留每位玩家的故事：

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

伺服器會在每分鐘、玩家離開時，以及伺服器關閉時儲存。玩家在某個伺服器上時，其他伺服器無法載入同一個存檔。`server:Save(player)` 會立即儲存。

## 限制與檢查

- 編譯後的故事與狀態會留在伺服器上。用戶端只能傳送目前回合的編號與選項的索引，平均每秒最多 5 次，短時間內最多連續 10 次。
- 所有故事合計，每個影格最多使用約 4 毫秒。
- 一個回合在執行 2 秒或輸出 500 行後會停止。故事接著會回到上一個回合，而 `onError` 會收到原因。
- 玩家輸入的文字必須先通過 Roblox 的文字過濾，故事才能顯示給其他人。

## 範例

範例地點（place）包含兩個角色、一間商店、一個背包中的物品、打字音效，以及跟隨說話者的鏡頭：

```sh
rojo build example.project.json -o example.rbxl
```

在 Studio 中開啟它，然後按下 Play。它的腳本位於資料夾 [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example)。
