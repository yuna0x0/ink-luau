---
title: 簡介
description: ink 與 ink-luau 是什麼，以及你的專案需要哪些部分。
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) 是 inkle 開發的腳本語言，用來撰寫帶有選項的故事。故事是一個文字檔，其中也包含分支、變數與邏輯：

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau 是由社群製作的移植版，將 ink 的編譯器與執行階段移植到 Luau。遊戲向故事取得下一行文字與目前的選項，並決定如何顯示。

## 該使用哪個部分

| 你想要 | 使用 |
| --- | --- |
| 在任何 Luau 程式中執行故事 | [ink 模組](../../guides/play/) |
| 在 Roblox Studio 中撰寫故事 | [Studio 外掛程式](../../roblox/studio-plugin/) |
| 在 Roblox 遊戲中進行對話 | [InkRoblox](../../roblox/games/)，其中包含 ink 模組 |
| 用 TypeScript 撰寫遊戲 | [npm 套件](../../roblox/roblox-ts/) |
| 在命令列編譯故事 | [Lune 指令](../../guides/command-line/) |

## 相容性

- 移植版依循 ink 1.2.1 再加上一個提交（[`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)）。
- 由 inklecate 或 Inky 編譯的故事，只要格式版本為 18 到 21 就能載入。
- 存檔使用官方執行階段的格式，版本為 10。
- ink 模組只使用 Luau 標準程式庫，並在 Roblox Studio、Lune 與 Luau 命令列中測試。

## 下一步

- [安裝](../installation/)程式庫，然後[製作第一個故事](../first-story/)。
- 剛接觸 ink？請閱讀 [ink 導覽](../tour/)，或開啟[試玩區](../../playground/)。
