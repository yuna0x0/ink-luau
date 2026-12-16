---
title: 執行故事
description: 讀取文字與選項、儲存進度，並讓遊戲保持流暢。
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

名稱與 C# 執行階段相同，因此 inkle 的 [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) 也適用。

## 與 C# 的差異

- 第一個選項的索引是 1。存檔保留 C# 的編號，因此在兩邊都能使用。
- `onError` 等事件是欄位，各自存放一個函式。
- Luau 的整數值會成為 ink 的整數。請參閱[數字與清單](../values/)。
- `EvaluateFunction` 會傳回結果與輸出的文字。

## 處理錯誤

設定 `onError` 可以接收故事的錯誤與警告。沒有設定時，`Continue` 會以 Luau 錯誤的形式拋出它們。

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

發生 `"Error"` 之後，故事目前的 flow 會停止。發生 `"Warning"` 之後，故事會繼續。

## 從 knot 開始

`ChoosePathString` 會前往某個 knot 或 stitch。其餘引數會傳給它的參數：

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## 儲存與載入

`story.state` 是玩家的進度：

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

存檔包含變數、造訪次數、flow 與目前的選項，但不包含故事本身。無效的存檔會拋出錯誤，狀態則維持不變。

:::caution
請只載入從你自己的儲存空間讀取的存檔。存檔可以設定故事中的任何變數。
:::

## 限制時間

故事可能包含耗時的計算，或是無窮迴圈。`ContinueAsync` 會在指定的毫秒數之後停止，並在下次呼叫時繼續處理同一行：

```luau
-- 每個影格執行一次
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

在這一行完成之前，`canContinue` 會一直是 true。

## flow

flow 是同一個故事中各自獨立的位置，並共用故事的變數，例如同時進行的兩段對話：

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
