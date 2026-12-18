---
title: 這個網站
description: 修改文件與試玩區。
sidebar:
  order: 5
---

這個網站使用 [Astro](https://astro.build) 與 [Starlight](https://starlight.astro.build) 製作。需要 Node 22.12 或更新版本，以及 [pnpm](https://pnpm.io)。

```sh
cd site
pnpm install
pnpm dev
```

| 指令 | 用途 |
| --- | --- |
| `pnpm dev` | 在你的電腦上執行網站，並隨著頁面的變更更新 |
| `pnpm build` | 將網站寫入 `site/dist` |
| `pnpm test` | 執行試玩區的引擎，並檢查翻譯與建置後網站的連結 |
| `pnpm run deploy` | 建置、測試並發佈網站。供維護者在執行 `pnpm wrangler login` 之後使用 |

## 頁面

- 指南位於 `site/src/content/docs`。
- `reference` 中的頁面由 `tools/reference.mjs` 根據 `modules/ink/src`、`modules/roblox/src` 與 `modules/ink/index.d.ts` 中的型別與註解產生。請修改該處的註解，而不是頁面。執行 `pnpm prepare-files` 可以重新產生頁面。
- 連結到其他頁面時，請使用相對位址，例如 `../../guides/play/`。

## 翻譯

網站提供 Roblox Studio 支援的語言。API 參考只有英文版。

- 每種語言的頁面各有一個資料夾，例如 `site/src/content/docs/ja`。沒有翻譯的頁面會以英文顯示。
- 頁首、頁尾與試玩區的文字位於 `site/src/content/i18n`。
- 試玩區的故事位於 `site/src/playground/examples`。
- knot 與 divert 等 ink 術語維持英文。除了註解之外，程式碼在所有語言中都相同。
- 如果你變更英文頁面，也請變更它的翻譯。`node tools/translations.mjs ja` 會將某個語言的標題、程式碼、連結與清單與英文頁面比較。

這些翻譯由 AI 產生，尚未經過母語人士審閱。歡迎提出修正。

## 試玩區

`tools/engine.mjs` 會將 `modules/ink/src` 的模組與 Luau 的官方 Web 建置版本合併成一個腳本。Web 建置版本只會下載一次，並以總和檢查碼驗證。瀏覽器中的 Worker 會用這個腳本編譯並執行故事，並在每次變更後重新套用先前的選擇。
