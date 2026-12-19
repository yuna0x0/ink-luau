---
title: Rojo 與其他編輯器
description: 將 ink 檔案保存在磁碟上，用其他編輯器編輯，再用 Rojo 建置到地點中。
sidebar:
  order: 6
---
編輯器的專案是 `ServerStorage > InkStories` 中的一個資料夾。[Rojo](https://rojo.space) 專案可以用檔案建置出同樣的資料夾，這樣就可以在其他編輯器中撰寫故事。

## 檔案

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

請將一個故事的 ink 檔案放在同一個資料夾中。`INCLUDE chapter.ink` 會依名稱尋找檔案。

請將檔案儲存為 UTF-8。行尾可以是 LF 或 CRLF，檔案開頭的位元組順序記號（BOM）也可以接受。Rojo 會拒絕使用其他編碼的文字檔。

## 專案檔

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` 會在每個檔案的名稱中保留 `.ink`。如果沒有設定，Rojo 會將物件命名為 `main` 和 `chapter`，編輯器就無法開啟專案。
- `InkMain` 是主檔案的名稱。
- `Compiled` 是遊戲執行的故事。沒有這個項目時，地點中只有 ink 檔案：請在編輯器中開啟專案，然後選擇「**將專案儲存到地點**」來建置故事。

## 建置

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

第一個指令的說明請參閱[命令列](../../guides/command-line/)。檔案變更後，請再次執行這兩個指令。

在 Studio 的編輯器中儲存的故事會變更地點，不會變更檔案。

## 即時同步

```sh
rojo serve
```

在 Studio 中連線 Rojo 外掛程式。儲存到檔案的變更會同步到地點，編輯器中已開啟的專案也會隨之更新。編輯器中尚未儲存的文字會保留。如果同一個檔案在編輯器和磁碟上都有變更，編輯器會將你的文字保留為本機草稿。

專案開啟期間，編輯器還會在這類變更之後將新版本寫入 `Compiled`，Studio 可以將其作為一個步驟復原。該版本由已儲存的檔案產生。編輯器中未儲存的文字不包含在內。無法編譯的檔案不會更動已儲存的版本。要關閉此行為，請在編輯器設定中取消勾選「**外部變更後重新建置**」。

狀態「**檔案已儲存，遊戲仍使用上一版**」表示 `Compiled` 比 ink 檔案舊。請再次執行編譯指令。如果專案檔中沒有 `Compiled` 這個項目，請選擇「**將專案儲存到地點**」。

Rojo 連線時，會用檔案覆寫編輯器儲存的內容。想保留的變更請在檔案中進行。如果專案檔中有 `Compiled` 這個項目，它也會被覆寫。
