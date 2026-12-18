---
title: roblox-ts
description: 在 TypeScript 中使用 ink、InkRoblox 和 InkDebugger。
sidebar:
  order: 5
---

[只安裝編譯器和執行階段](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## 安裝

**多人對話**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

在 `tsconfig.json` 的 `compilerOptions` 中加入這個 scope：

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

請在 Rojo 中分別對應每個套件。若範圍內含 InkDebugger，請勿共用整個範圍。

若只使用 ink，請省略 Rojo 中的 `ink-roblox` 項目。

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
<summary>Studio 偵錯工具（選用）</summary>

將 InkDebugger 放在 ServerScriptService 下。請只使用測試資料。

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

- TypeScript 的陣列從 0 開始，但第一個選項的 `index` 是 1。請將 `choice.index` 原樣傳給 `ChooseChoiceIndex`。
- `new ink.Compiler(source).Compile()` 會編譯 ink 原始碼。如果你傳入 `errorHandler`，請檢查結果不是 `undefined`。
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` 會讀取兩個傳回值。

請參閱[宣告](../../reference/roblox-ts/)。
