---
title: Studio 外掛程式
description: 在 Roblox Studio 中撰寫、預覽與儲存 ink 故事。
sidebar:
  order: 1
---

## 安裝

1. 使用 `rojo build plugin.project.json -o InkStudio.rbxm` 建置外掛程式。
2. 將 `InkStudio.rbxm` 複製到 Studio 的本機 Plugins 資料夾，然後重新啟動 Studio。
3. 在編輯模式中，從 Plugins 工具列開啟 **ink**。

## 撰寫故事

- 你可以試用範例、按一下**新增**來建立故事，或按一下**匯入**來選取 UTF-8 編碼的 `.ink` 檔案。請一次選取主檔案與它引入的所有檔案。即使位於不同資料夾，檔案名稱也不能重複。
- 如果有 `main.ink`，外掛程式會從它開始，否則從第一個檔案開始。若要變更，請選取分頁，然後按一下**設為主檔案**。
- 分頁就是開啟中的檔案。**×** 會關閉分頁，檔案仍保留在專案中。分頁前面的清單按鈕會顯示專案的所有檔案。你可以在那裡開啟檔案，或按一下**重新命名**或**刪除**。按兩下分頁也可以重新命名檔案。儲存時，已刪除的檔案會從地點中移除。
- **+** 會新增檔案，並在主檔案中加入對應的 `INCLUDE` 行。重新命名或刪除檔案時，引入該檔案的行也會隨之變更。主檔案不能刪除。
- 按一下建議即可插入。按一下底部的訊息，即可跳到對應的行。游標所在的行與欄顯示在底部角落。

## 預覽

停止輸入片刻後，預覽會隨之更新，並保留到目前為止做出的選擇。

- **試玩**可以選擇要從哪個 knot 或 stitch 開始。
- **返回**會回到先前的選擇。
- **狀態**會顯示變數。

預覽中沒有遊戲的函式。`EXTERNAL` 函式會使用它在 [ink 中的備用函式](../../guides/game/#external-functions)。

## 儲存

故事編譯成功後，按一下**儲存**，然後在 Studio 中儲存地點（place）。在此之前，變更只存在於記憶體中。你匯入的檔案不會變更。

專案位於 Explorer 的 `ServerStorage.InkStories` 底下。按兩下其中的檔案，即可在 ink 編輯器中開啟。這些檔案是不含程式碼的模組腳本，因此 Studio 可能會要求你允許外掛程式加入腳本。若要用按鍵開啟編輯器，請在 **File > Customize Shortcuts** 中為**開啟 ink 編輯器**設定按鍵。

## 在遊戲中使用故事

`Stories.read` 會傳回專案中編譯後的故事，可以用於 [`Server`](../games/) 或 `ink.Story.new`：

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## 語言

外掛程式使用 Studio 的語言（**File > Studio Settings** 中的 **Language**）：德文、英文、西班牙文、法文、印尼文、義大利文、日文、韓文、波蘭文、巴西葡萄牙文、泰文、土耳其文、越南文，以及簡體中文與繁體中文。其他語言會顯示英文。變更語言後，請重新啟動 Studio。ink 編譯器的訊息為英文。
