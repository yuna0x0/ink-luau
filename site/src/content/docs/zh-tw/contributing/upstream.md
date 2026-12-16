---
title: 與官方 ink 比較
description: 如何以 inkle 的編譯器與執行階段為基準，測試這個移植版。
sidebar:
  order: 3
---

`tests/stories` 中的故事由官方 C# 程式編譯並執行。測試會將這個移植版編譯出的 JSON、文字、標籤、選項、錯誤與存檔，與官方程式的輸出比較。

## 新增故事

1. 在 `tests/stories/cases` 中新增一個資料夾，並比照其他資料夾放入 `story.ink`。
2. 將 [ink](https://github.com/inkle/ink) 的副本放在這個儲存庫旁邊，並切換到 `agent/knowledge/upstream.md` 中的提交。
3. 使用 .NET 8 SDK 或更新版本，重新產生預期結果：

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. 執行測試。

## 跟進 ink 的新版本

`agent/knowledge/upstream.md` 記載了移植所依據的提交與操作步驟。簡單來說：閱讀該提交之後 `ink-engine-runtime` 與 `compiler` 的變更，移植這些變更，為新的行為新增故事，然後重新產生結果。
