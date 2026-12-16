---
title: 翻譯
description: 使用 Roblox 在地化表格翻譯文字與選項。
sidebar:
  order: 4
---

## 標記文字

使用標籤 `loc` 為一行文字或一個選項指定鍵，並使用 `arg` 傳入其中的變數：

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## 收集文字

[編譯故事](../../guides/command-line/)，然後產生表格：

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

變數在表格中寫成 `{name}`，翻譯時可以放在句子中的其他位置。為每種語言新增一欄，然後在 Studio 中將檔案匯入為 `LocalizationTable`。故事變更後，請再次執行這個指令，翻譯會保留下來。

查看 [The Last Ferry 的翻譯表](https://github.com/yuna0x0/ink-luau/blob/main/example/strings.csv)，瞭解 15 種語言的譯文如何使用硬幣數量和搭船次數這兩個參數。

範例也使用 `ui.talk`、`ui.captain` 和 `ui.clerk` 翻譯互動提示。透過 `DialogueView` 的 `translateSpeaker` 選項，對話框上方會顯示相同的角色名稱。播放動畫時仍使用原本的 `speaker` 標籤。

## 顯示翻譯

在用戶端，將 `translate` 傳給[對話框](../dialogue/)：

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` 會使用本機玩家的語言，並等待表格載入完成。沒有鍵或沒有翻譯的文字，會依照故事中的原文顯示。

在 Studio 中開啟 **Test > Player Emulator**，勾選 **Enable Test Profile**，設定 **Locale** 後再開始測試。切換語言後，請停止測試再重新開始。
