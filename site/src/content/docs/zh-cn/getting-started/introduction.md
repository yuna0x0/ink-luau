---
title: 简介
description: ink 和 ink-luau 是什么，以及你的项目需要哪些部分。
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) 是 inkle 开发的脚本语言，用来编写带有选项的故事。故事是一个文本文件，其中也包含分支、变量和逻辑：

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau 是由社区制作的移植版，将 ink 的编译器和运行时移植到 Luau。游戏向故事获取下一行文本和当前的选项，并决定如何显示。

## 该使用哪个部分

| 你想要 | 使用 |
| --- | --- |
| 在任何 Luau 程序中运行故事 | [ink 模块](../../guides/play/) |
| 在 Roblox Studio 中编写故事 | [Studio 插件](../../roblox/studio-plugin/) |
| 在 Roblox 游戏中进行对话 | [InkRoblox](../../roblox/games/)，其中包含 ink 模块 |
| 用 TypeScript 编写游戏 | [npm 包](../../roblox/roblox-ts/) |
| 在命令行中编译故事 | [Lune 命令](../../guides/command-line/) |

## 兼容性

- 移植版遵循 ink 1.2.1 再加上一个提交（[`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)）。
- 由 inklecate 或 Inky 编译的故事，只要格式版本为 18 到 21 就可以加载。
- 存档使用官方运行时的格式，版本为 10。
- ink 模块只使用 Luau 标准库，并在 Roblox Studio、Lune 和 Luau 命令行中测试。

## 后续步骤

- [安装](../installation/)这个库，然后[制作第一个故事](../first-story/)。
- 刚接触 ink？阅读 [ink 导览](../tour/)，或打开[演练场](../../playground/)。
