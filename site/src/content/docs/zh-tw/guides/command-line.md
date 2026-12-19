---
title: 命令列
description: 使用 Lune 編譯故事，並收集要翻譯的文字。
sidebar:
  order: 5
---

**在 Lune 專案中**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

儲存庫提供兩個 [Lune](https://lune-org.github.io/docs) 指令。執行 `rokit install` 之後，請在儲存庫的資料夾中執行這些指令。

## compile

將 ink 檔案編譯成 JSON。

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| 選項 | 意義 |
| --- | --- |
| `-o PATH` | 輸出檔案。預設為輸入檔案的名稱加上 `.json` |
| `-c`、`--count-all-visits` | 計算所有 knot、stitch、選項與 gather 的造訪次數 |

`INCLUDE` 的路徑相對於主檔案所在的資料夾，而且不能超出該資料夾。

原始碼檔案使用 UTF-8。行尾可以是 LF 或 CRLF，檔案開頭的位元組順序記號（BOM）也可以接受。編譯器也能讀取帶有位元組順序記號的 UTF-16 和 UTF-32 檔案，包括透過 `INCLUDE` 載入的檔案。

## strings

將已編譯故事中的文字收集到表格中，供 Roblox 的在地化功能使用。

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

故事變更後，請再次執行這個指令。檔案中的翻譯會保留下來。請參閱[翻譯](../../roblox/translations/)。
