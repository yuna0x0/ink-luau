---
title: roblox-ts
description: 在 TypeScript 中使用 ink、InkRoblox 和 InkDebugger。
sidebar:
  order: 5
---

[只安装编译器和运行时](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## 安装

**多人对话**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

检查 `tsconfig.json` 中的 `compilerOptions`。保留项目所需的其他类型定义路径。

```json
"typeRoots": ["node_modules/@rbxts"]
```

在 Rojo 中分别映射每个包。如果作用域包含 InkDebugger，请勿共享整个作用域。

如果只使用 ink，请省略 Rojo 中的 `ink-roblox` 条目。

[default.project.json](https://github.com/yuna0x0/ink-luau/blob/main/tests/roblox-ts/default.project.json)

**ReplicatedStorage > rbxts_include**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": {
    "$className": "Folder",
    "ink": { "$path": "node_modules/@rbxts/ink" },
    "ink-roblox": { "$path": "node_modules/@rbxts/ink-roblox" }
  }
}
```

```ts
import { Server } from "@rbxts/ink-roblox";

const server = new Server({ story: json });
```

<details>
<summary>Studio 调试器（可选）</summary>

将 InkDebugger 放在 ServerScriptService 下。请只使用测试数据。

```sh
npm install @rbxts/ink-debugger
```

**ServerScriptService**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": {
    "$className": "Folder",
    "ink-debugger": { "$path": "node_modules/@rbxts/ink-debugger" }
  }
}
```

```ts
import { attach } from "@rbxts/ink-debugger";

if (game.GetService("RunService").IsStudio()) {
    attach(server, "View");
}
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## 迁移

| 旧包名（≤ 0.2.1） | 新包名（≥ 0.2.2） |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. 在 `package.json` 中只替换用到的 ink 包。为这些包选择相同的版本，然后运行 `npm install` 更新锁文件。
2. 同时更新 TypeScript 的导入语句和 Rojo 路径。如果原本共享整个 `@rbxts` 文件夹，请改为逐个映射需要共享的包，包括游戏使用的其他库。InkDebugger 只放在服务器端。
3. 仅当其他包不再需要 `node_modules/@yuna0x0` 时，才从 `typeRoots` 中移除该路径。运行 `npx rbxtsc` 重新编译。

## 使用

```ts
import ink from "@rbxts/ink";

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
