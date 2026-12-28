---
title: roblox-ts
description: TypeScript から ink、InkRoblox、InkDebugger を使います。
sidebar:
  order: 5
---

[コンパイラーとランタイムのみ](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## インストール

**マルチプレイの会話**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

`tsconfig.json` の `compilerOptions` を確認します。プロジェクトで必要な他の型定義のパスは残してください。

```json
"typeRoots": ["node_modules/@rbxts"]
```

Rojo でパッケージごとに配置します。InkDebugger を含むスコープ全体を共有しないでください。

ink だけを使う場合は、Rojo の `ink-roblox` の行を省きます。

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
<summary>Studio デバッガー（任意）</summary>

InkDebugger は ServerScriptService の下に置き、テスト用データだけを使ってください。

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

## 移行

| 旧パッケージ（≤ 0.2.1） | 新パッケージ（≥ 0.2.2） |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. `package.json` で使用中の ink パッケージだけを置き換えます。すべて同じバージョンにそろえ、`npm install` でロックファイルを更新します。
2. TypeScript のインポートと Rojo のパスを一緒に更新します。`@rbxts` フォルダー全体を共有している場合は、ゲームで使う他のライブラリも含め、共有するパッケージごとにパスを指定します。InkDebugger はサーバーにのみ配置します。
3. 他のパッケージで必要なければ、`typeRoots` から `node_modules/@yuna0x0` を削除します。`npx rbxtsc` で再ビルドします。

## 使い方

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

- TypeScript の配列は 0 から始まりますが、最初の選択肢の `index` は 1 です。`choice.index` は変更せずに `ChooseChoiceIndex` に渡してください。
- `new ink.Compiler(source).Compile()` は ink ソースをコンパイルします。`errorHandler` を渡す場合は、結果が `undefined` でないことを確認してください。
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` で、2 つの戻り値を両方受け取れます。

[型宣言](../../reference/roblox-ts/)もご覧ください。
