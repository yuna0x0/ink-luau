---
title: 命令行
description: 使用 Lune 编译故事，并收集要翻译的文本。
sidebar:
  order: 5
---

**在 Lune 项目中**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

仓库提供两个 [Lune](https://lune-org.github.io/docs) 命令。运行 `rokit install` 之后，在仓库的文件夹中运行这些命令。

## compile

将 ink 文件编译为 JSON。

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| 选项 | 含义 |
| --- | --- |
| `-o PATH` | 输出文件。默认为输入文件的名称加上 `.json` |
| `-c`、`--count-all-visits` | 统计所有 knot、stitch、选项和 gather 的访问次数 |

`INCLUDE` 的路径相对于主文件所在的文件夹，并且不能超出该文件夹。

源代码文件使用 UTF-8。行尾可以是 LF 或 CRLF，文件开头的字节顺序标记（BOM）也可以接受。编译器也能读取带字节顺序标记的 UTF-16 和 UTF-32 文件，包括通过 `INCLUDE` 加载的文件。

## strings

将已编译故事中的文本收集到表格中，供 Roblox 的本地化功能使用。

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

故事更改后，请再次运行这个命令。文件中的翻译会保留下来。参见[翻译](../../roblox/translations/)。
