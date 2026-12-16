---
title: Roblox 游戏
description: 在服务器上为每个玩家运行故事，并在客户端显示。
sidebar:
  order: 2
---

`InkRoblox` 在服务器上为每个玩家运行故事。客户端会收到当前回合的文本和选项，再发回一个选择。使用 `rojo build roblox.project.json -o InkRoblox.rbxm` 构建模型，并放入 `ReplicatedStorage`。

## 服务器

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Studio 插件保存的项目，或任何已编译故事的 JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- 从 knot `captain` 开始
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` 会为每个玩家运行。请在这里绑定函数和观察函数。所有选项都列在 [API 参考](../../reference/server/#options)中。

## 客户端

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

[`DialogueView`](../dialogue/) 是示例界面。要使用自己的界面，请在其中显示 `turn.lines` 和 `turn.choices`。

## 回合

一个回合包含到下一组选项为止的所有文本；如果后面没有选项，则到内容结束为止。对话会以没有选项的回合结束。调用 `server:Start` 时如果没有指定路径，故事会从之前的位置继续。

要在回合之间更改故事，请使用 `server:GetStory(player)`，例如在 `onTurn` 中：

```luau
server:GetStory(player).variablesState.trips = 3
```

## 存档

传入数据存储（data store），即可保留每个玩家的故事：

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

服务器会在每分钟、玩家离开时，以及服务器关闭时保存。玩家在某个服务器上时，其他服务器无法加载同一个存档。`server:Save(player)` 会立即保存。

## 限制和检查

- 编译后的故事和状态会留在服务器上。客户端只能发送当前回合的编号和选项的索引，平均每秒最多 5 次，短时间内最多连续 10 次。
- 所有故事合计，每帧最多使用约 4 毫秒。
- 一个回合在运行 2 秒或输出 500 行后会停止。故事随后会回到上一个回合，而 `onError` 会收到原因。
- 玩家输入的文本必须先通过 Roblox 的文本过滤，故事才能显示给其他人。

## 示例

示例地点（place）包含两个角色、一家商店、一个背包中的物品、打字音效，以及跟随说话者的镜头：

```sh
rojo build example.project.json -o example.rbxl
```

在 Studio 中打开它，然后点击 Play。它的脚本位于文件夹 [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example)。
