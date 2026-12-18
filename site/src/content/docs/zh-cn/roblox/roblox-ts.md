---
title: roblox-ts
description: 在 TypeScript 中使用 ink、InkRoblox 和 InkDebugger。
sidebar:
  order: 5
---

[只安装编译器和运行时](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## 安装

**多人对话**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

在 `tsconfig.json` 的 `compilerOptions` 中添加这个作用域：

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

在 Rojo 中分别映射每个包。如果作用域包含 InkDebugger，请勿共享整个作用域。

如果只使用 ink，请省略 Rojo 中的 `ink-roblox` 条目。

[default.project.json](https://github.com/yuna0x0/ink-luau/blob/main/tests/roblox-ts/default.project.json)

**ReplicatedStorage > rbxts_include**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": { "$path": "node_modules/@rbxts" },
  "@yuna0x0": {
    "$className": "Folder",
    "ink-luau": { "$path": "node_modules/@yuna0x0/ink-luau" },
    "ink-roblox": { "$path": "node_modules/@yuna0x0/ink-roblox" }
  }
}
```

```ts
import { Server } from "@yuna0x0/ink-roblox";

const server = new Server({ story: json });
```

<details>
<summary>Studio 调试器（可选）</summary>

将 InkDebugger 放在 ServerScriptService 下。请只使用测试数据。

```sh
npm install @yuna0x0/ink-roblox-debugger
```

**ServerScriptService**

```json
"node_modules": {
  "$className": "Folder",
  "@yuna0x0": {
    "$className": "Folder",
    "ink-roblox-debugger": { "$path": "node_modules/@yuna0x0/ink-roblox-debugger" }
  }
}
```

```ts
import { attach } from "@yuna0x0/ink-roblox-debugger";

if (game.GetService("RunService").IsStudio()) {
    attach(server, "View");
}
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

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
