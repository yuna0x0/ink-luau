---
title: Studio 插件
description: 开发插件和修改它的翻译。
sidebar:
  order: 4
---

## 构建

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

将文件复制到 Studio 的本地 Plugins 文件夹。不使用 Studio API 的部分位于 `plugin/core`，例如语法高亮、建议和预览，测试则位于 `tests/authoring.luau`。其余部分请在 Studio 中手动检查，包括浅色和深色主题，以及最小的窗口尺寸。

## 翻译

每种语言都是 `plugin/core/languages` 中的一个文件，键与 `en.luau` 相同。

- 要修正翻译，请修改该语言的文件。
- 要添加语言，请复制 `en.luau`，以语言代码命名，并添加到 `plugin/core/Language.luau` 的 `Language.all`。
- 请保留文本中的 `{name}`，它会被替换为实际的值。
- knot 和 divert 等 ink 术语保持英文。

测试会检查每种语言是否具有所有的键和值。这些翻译由 AI 生成，尚未经过母语者审阅。欢迎提出修正。
