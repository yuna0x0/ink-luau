---
title: 第一個故事
description: 編譯故事、輸出每一行文字，並做出選擇。
sidebar:
  order: 3
---

這個程式會編譯一個故事，並執行到結束。它每次都選擇第一個選項。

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

-- 原始碼無效時會拋出錯誤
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

輸出結果如下：

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

所有故事都用這個迴圈執行：

1. 當 [`canContinue`](../../reference/story/#cancontinue) 為 true 時，[`Continue`](../../reference/story/#continue) 會傳回下一行文字，結尾帶有換行字元。
2. 接著，[`currentChoices`](../../reference/story/#currentchoices) 會包含玩家的選項。如果沒有任何選項，故事就結束了。
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) 會做出選擇，之後故事就能繼續。

## 只編譯一次

遊戲發佈時，通常附上編譯後的故事，而不是原始碼。`story:ToJson()` 會傳回編譯後的故事，[`compile` 指令](../../guides/command-line/)則會把它寫入檔案：

```luau
local story = ink.Story.new(json)
```

接下來，請參閱如何[將故事連接到遊戲](../../guides/game/)，或如何在 [Roblox 遊戲](../../roblox/games/)中為每位玩家執行故事。
