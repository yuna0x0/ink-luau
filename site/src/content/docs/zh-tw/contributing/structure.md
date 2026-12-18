---
title: 結構
description: 儲存庫中各個部分的位置。
sidebar:
  order: 2
---

| 資料夾 | 內容 |
| --- | --- |
| `modules/ink/src` | 執行階段，以及位於 `modules/ink/src/compiler` 的編譯器 |
| `modules/roblox/src` | Roblox 整合層。`modules/roblox/src/core` 不使用 Roblox API |
| `modules/debugger` | 在 Studio 中檢查變數 |
| `modules/cli` | 編譯故事並匯出翻譯 |
| `starter` | NPC 與對話範本 |
| `plugin` | Studio 外掛程式。`plugin/core` 不使用 Studio API |
| `example` | 範例地點（place） |
| `place` | 所有地點共用的設定 |
| `tests` | 測試，包含故事與預期結果 |
| `tools` | Lune 指令、C# 參考程式與其他腳本 |
| `site` | 這個網站 |
| `agent` | 專案的決策、研究與進度 |

## 執行階段與編譯器

`modules/ink/src/init.luau` 會匯出公開 API。

| 模組 | 用途 |
| --- | --- |
| `Story` | 執行內容，並提供公開方法 |
| `StoryState`、`CallStack`、`VariablesState`、`StatePatch` | 玩家的進度 |
| `Objects`、`Path`、`Serialisation`、`SimpleJson` | 編譯後的故事與它的 JSON |
| `NativeFunctions`、`Numbers`、`SeededRandom` | 運算子、數字型別與隨機數，行為與 .NET 相同 |
| `InkList`、`ListDefinition`、`ListDefinitions` | 清單 |
| `HostValues` | 在 Luau 的值與 ink 的值之間轉換 |
| `compiler/Parser`、`compiler/Expression`、`compiler/Source` | 讀取 ink 原始碼 |
| `compiler/Weave`、`compiler/Branches`、`compiler/Emitter` | 產生執行階段物件 |

## 決策

`agent/decisions` 為每個較大的決策保存一份編號記錄，例如 API、數字型別、編輯器與 Roblox 整合層。決策變更時，會新增一份記錄。
