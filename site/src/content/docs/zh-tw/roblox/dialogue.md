---
title: 對話框
description: 使用 DialogueView 顯示回合，並加入音效、動畫與鏡頭。
sidebar:
  order: 3
---

`DialogueView` 會逐行顯示一個回合的文字，然後顯示選項。它支援滑鼠、觸控、鍵盤與遊戲控制器，也能配合手機、平板電腦、電腦與電視的畫面。你可以複製這個模組，再依照遊戲的需求修改。

![Roblox 遊戲中與船長的對話，有三個選項](~/assets/screenshots/game.webp)

![手機上的同一段對話](~/assets/screenshots/game-phone.webp)

## 說話者

標籤可以在文字上方顯示名稱：

```ink
The ferry leaves soon. # speaker: Captain
```

## 音效、動畫與鏡頭

每一行出現時，`onLine` 會收到該行文字與它的標籤。每個字元出現時，`onType` 會收到該字元：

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

如果玩家讓一行文字直接顯示完畢，其餘字元不會呼叫 `onType`。啟用減少動態效果時，文字會一次全部出現，也不會呼叫 `onType`。

## 不使用伺服器

這個檢視不依賴 `Server` 與 `Client`。在用戶端執行的故事，也能用相同格式的回合顯示文字：

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

只有在故事不會造成持續的影響時，才在用戶端執行故事，因為玩家可以改變自己用戶端的行為。

所有選項與方法都列在 [API 參考](../../reference/dialogue-view/)中。
