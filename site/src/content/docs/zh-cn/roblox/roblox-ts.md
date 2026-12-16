---
title: roblox-ts
description: 在 roblox-ts 游戏中使用 ink 模块。
sidebar:
  order: 5
---

npm 包 `@yuna0x0/ink-luau` 包含编译器、运行时和 TypeScript 声明。它不包含 Roblox 集成层。

## 安装

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**从源码安装** 在仓库中运行 `pnpm pack --out ink.tgz`。将 `ink.tgz` 复制到游戏文件夹，然后在该文件夹中运行 `pnpm add ./ink.tgz`。

在 `tsconfig.json` 的 `compilerOptions` 中添加这个作用域：

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

在 Rojo 项目文件的 `ReplicatedStorage.rbxts_include` 下，映射这两个作用域：

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

## 使用

```ts
import ink from "@yuna0x0/ink-luau";

const story = new ink.Story(json);
while (story.canContinue) {
	print(story.Continue(), story.currentTags);
}

const first = story.currentChoices[0];
if (first !== undefined) {
	story.ChooseChoiceIndex(first.index);
}
```

- TypeScript 的数组从 0 开始，但第一个选项的 `index` 是 1。请将 `choice.index` 原样传给 `ChooseChoiceIndex`。
- `new ink.Compiler(source).Compile()` 编译 ink 源代码。如果你传入 `errorHandler`，请检查结果不是 `undefined`。
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` 读取两个返回值。

参见[声明](../../reference/roblox-ts/)。
