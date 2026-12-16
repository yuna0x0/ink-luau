---
title: 与官方 ink 比较
description: 如何以 inkle 的编译器和运行时为基准，测试这个移植版。
sidebar:
  order: 3
---

`tests/stories` 中的故事由官方 C# 程序编译和运行。测试会将这个移植版编译出的 JSON、文本、标签、选项、错误和存档，与官方程序的输出比较。

## 添加故事

1. 在 `tests/stories/cases` 中添加一个文件夹，并参照其他文件夹放入 `story.ink`。
2. 将 [ink](https://github.com/inkle/ink) 的副本放在本仓库旁边，并切换到 `agent/knowledge/upstream.md` 中的提交。
3. 使用 .NET 8 SDK 或更高版本，重新生成预期结果：

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. 运行测试。

## 跟进 ink 的新版本

`agent/knowledge/upstream.md` 记载了移植所依据的提交和操作步骤。简单来说：阅读该提交之后 `ink-engine-runtime` 和 `compiler` 的更改，移植这些更改，为新的行为添加故事，然后重新生成结果。
