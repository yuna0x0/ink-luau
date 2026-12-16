---
title: Studio 外掛程式
description: 開發外掛程式與修改它的翻譯。
sidebar:
  order: 4
---

## 建置

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

將檔案複製到 Studio 的本機 Plugins 資料夾。不使用 Studio API 的部分位於 `plugin/core`，例如語法醒目提示、建議與預覽，測試則位於 `tests/authoring.luau`。其餘部分請在 Studio 中手動檢查，包括淺色與深色主題，以及最小的視窗大小。

## 翻譯

每種語言都是 `plugin/core/languages` 中的一個檔案，鍵與 `en.luau` 相同。

- 若要修正翻譯，請修改該語言的檔案。
- 若要新增語言，請複製 `en.luau`，以語言代碼命名，並加入 `plugin/core/Language.luau` 的 `Language.all`。
- 請保留文字中的 `{name}`，它會被替換成實際的值。
- knot 與 divert 等 ink 術語維持英文。

測試會檢查每種語言是否具有所有的鍵與值。這些翻譯由 AI 產生，尚未經過母語人士審閱。歡迎提出修正。
