---
title: 編譯故事
description: 編譯 ink 原始碼、處理錯誤，以及引入其他檔案。
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` 會傳回可以立即執行的 [`Story`](../../reference/story/)。`ToJson` 會以官方編譯器的格式傳回編譯後的故事，因此其他 ink 執行階段也能載入。

所有選項都列在 [API 參考](../../reference/compiler/#compileroptions)中。

## 錯誤與警告

沒有設定處理函式時，原始碼中的錯誤會以 Luau 錯誤的形式拋出。設定 `errorHandler` 之後，訊息會傳給它，而 `Compile` 在發生錯誤後會傳回 `nil`：

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

嚴重程度為 `"Error"`、`"Warning"`，或代表 `TODO:` 行的 `"Author"`。編譯器會在第一個錯誤處停止。

## 引入其他檔案

程式庫不會讀取檔案。若要使用 `INCLUDE`，請傳入具有兩個方法的 `fileHandler`：

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- 把 INCLUDE 後面的名稱轉換成路徑或鍵
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[`compile` 指令](../command-line/#compile)與 [Studio 外掛程式](../../roblox/studio-plugin/)會自動處理這件事。

## 計算所有造訪次數

對於 knot 與 stitch，編譯後的故事只計算故事中有用到的造訪次數。如果遊戲會使用 [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring) 讀取次數，請設定 `countAllVisits = true`。
