---
title: 本网站
description: 修改文档和演练场。
sidebar:
  order: 5
---

本网站使用 [Astro](https://astro.build) 和 [Starlight](https://starlight.astro.build) 制作。需要 Node 22.12 或更高版本，以及 [pnpm](https://pnpm.io)。

```sh
cd site
pnpm install
pnpm dev
```

| 命令 | 用途 |
| --- | --- |
| `pnpm dev` | 在你的电脑上运行网站，并随着页面的更改更新 |
| `pnpm build` | 将网站写入 `site/dist` |
| `pnpm test` | 运行演练场的引擎，并检查翻译和构建后网站的链接 |
| `pnpm run deploy` | 构建、测试并发布网站。供维护者在运行 `pnpm wrangler login` 之后使用 |

## 页面

- 指南位于 `site/src/content/docs`。
- `reference` 中的页面由 `tools/reference.mjs` 根据 `modules/ink/src`、`modules/roblox/src` 和 `modules/ink/index.d.ts` 中的类型和注释生成。请修改该处的注释，而不是页面。运行 `pnpm prepare-files` 可以重新生成页面。
- 链接到其他页面时，请使用相对地址，例如 `../../guides/play/`。

## 翻译

网站提供 Roblox Studio 支持的语言。API 参考只有英文版。

- 每种语言的页面各有一个文件夹，例如 `site/src/content/docs/ja`。没有翻译的页面会以英文显示。
- 页眉、页脚和演练场的文本位于 `site/src/content/i18n`。
- 演练场的故事位于 `site/src/playground/examples`。
- knot 和 divert 等 ink 术语保持英文。除了注释之外，代码在所有语言中都相同。
- 如果你更改英文页面，也请更改它的翻译。`node tools/translations.mjs ja` 会将某种语言的标题、代码、链接和列表与英文页面比较。

这些翻译由 AI 生成，尚未经过母语者审阅。欢迎提出修正。

## 演练场

`tools/engine.mjs` 会将 `modules/ink/src` 的模块与 Luau 的官方 Web 构建版本合并成一个脚本。Web 构建版本只会下载一次，并用校验和验证。浏览器中的 Worker 会用这个脚本编译和运行故事，并在每次更改后重新应用之前的选择。
