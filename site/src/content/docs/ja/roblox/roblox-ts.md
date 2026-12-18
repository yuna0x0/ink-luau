---
title: roblox-ts
description: TypeScript から ink、InkRoblox、InkDebugger を使います。
sidebar:
  order: 5
---

[コンパイラーとランタイムのみ](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## インストール

**マルチプレイの会話**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

`tsconfig.json` の `compilerOptions` にスコープを追加します。

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Rojo でパッケージごとに配置します。InkDebugger を含むスコープ全体を共有しないでください。

ink だけを使う場合は、Rojo の `ink-roblox` の行を省きます。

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
<summary>Studio デバッガー（任意）</summary>

InkDebugger は ServerScriptService の下に置き、テスト用データだけを使ってください。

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

## 使い方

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

- TypeScript の配列は 0 から始まりますが、最初の選択肢の `index` は 1 です。`choice.index` は変更せずに `ChooseChoiceIndex` に渡してください。
- `new ink.Compiler(source).Compile()` は ink ソースをコンパイルします。`errorHandler` を渡す場合は、結果が `undefined` でないことを確認してください。
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` で、2 つの戻り値を両方受け取れます。

[型宣言](../../reference/roblox-ts/)もご覧ください。
