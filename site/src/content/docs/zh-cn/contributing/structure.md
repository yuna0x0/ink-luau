---
title: 结构
description: 仓库中各个部分的位置。
sidebar:
  order: 2
---

| 文件夹 | 内容 |
| --- | --- |
| `modules/ink/src` | 运行时，以及位于 `modules/ink/src/compiler` 的编译器 |
| `modules/roblox/src` | Roblox 集成层。`modules/roblox/src/core` 不使用 Roblox API |
| `modules/debugger` | 在 Studio 中检查变量 |
| `modules/cli` | 编译故事并导出翻译 |
| `starter` | NPC 和对话模板 |
| `plugin` | Studio 插件。`plugin/core` 不使用 Studio API |
| `example` | 示例地点（place） |
| `place` | 所有地点共用的设置 |
| `tests` | 测试，包含故事和预期结果 |
| `tools` | Lune 命令、C# 参考程序和其他脚本 |
| `site` | 本网站 |
| `agent` | 项目的决策、研究和进度 |

## 运行时和编译器

`modules/ink/src/init.luau` 导出公开 API。

| 模块 | 用途 |
| --- | --- |
| `Story` | 运行内容，并提供公开方法 |
| `StoryState`、`CallStack`、`VariablesState`、`StatePatch` | 玩家的进度 |
| `Objects`、`Path`、`Serialisation`、`SimpleJson` | 编译后的故事和它的 JSON |
| `NativeFunctions`、`Numbers`、`SeededRandom` | 运算符、数字类型和随机数，行为与 .NET 相同 |
| `InkList`、`ListDefinition`、`ListDefinitions` | 列表 |
| `HostValues` | 在 Luau 的值和 ink 的值之间转换 |
| `compiler/Parser`、`compiler/Expression`、`compiler/Source` | 读取 ink 源代码 |
| `compiler/Weave`、`compiler/Branches`、`compiler/Emitter` | 生成运行时对象 |

## 决策

`agent/decisions` 为每个较大的决策保存一份带编号的记录，例如 API、数字类型、编辑器和 Roblox 集成层。决策更改时，会新增一份记录。
