---
title: 將故事連接到遊戲
description: 從故事呼叫遊戲，以及從遊戲讀取或變更故事。
sidebar:
  order: 3
---

| 目的 | 使用 |
| --- | --- |
| 從故事呼叫遊戲 | [外部函式](#external-functions) |
| 指定一行文字的呈現方式 | [標籤](#tags) |
| 共用值 | [變數](#variables) |
| 向故事查詢資訊 | [故事的函式](#functions-of-the-story) |

## 外部函式

在故事中宣告函式。ink 中的同名函式是它的備用函式，用於沒有遊戲的場合，例如預覽：

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

在第一次呼叫 `Continue` 之前，綁定 Luau 函式：

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

函式會直接收到引數，並且可以傳回數字、文字、布林值或清單。函式不應該 yield（暫停執行），因為這時故事正執行到一個步驟的中途。

### 沒有副作用的函式

故事會比顯示的那一行稍微提前執行，以判斷接下來的文字是否屬於同一行。預設情況下，外部函式不會被提前呼叫。如果函式只傳回值，請將 `true` 作為最後一個引數傳入。這樣函式就可能提前被呼叫，也可能被呼叫多次：

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

只要函式會變更遊戲，就請使用預設設定。

### 備用函式

設定 `story.allowExternalFunctionFallbacks = true` 後，所有未綁定的函式都會改用 ink 函式。否則，缺少函式時，第一次呼叫 `Continue` 就會出現錯誤。

## 標籤

`currentTags` 包含目前這一行的標籤，`choice.tags` 包含選項的標籤，`globalTags` 則包含故事開頭的標籤。標籤是沒有固定格式的文字。常見的形式是名稱加上值：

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

標籤可以包含故事中的值，例如 `# mood: {mood}`。

## 變數

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

只有故事以 `VAR` 或 `LIST` 宣告的變數才能設定或觀察。觀察函式會在 `Continue` 之後呼叫一次，並收到最後的值。

## 故事的函式

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

這會呼叫故事中的 `=== function price(item)`。第二個值是函式輸出的文字。

## 安全性

- 故事只能呼叫遊戲綁定的函式。執行階段不會執行故事或存檔中的程式碼，也不會依名稱查詢全域變數。
- 如果函式會造成持續的影響，請檢查它的引數，就像檢查其他輸入一樣。
- 在多人遊戲中，請在伺服器上執行故事。請參閱 [Roblox 遊戲](../../roblox/games/)。
