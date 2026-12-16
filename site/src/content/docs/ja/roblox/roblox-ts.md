---
title: roblox-ts
description: roblox-ts のゲームで ink モジュールを使います。
sidebar:
  order: 5
---

npm パッケージ `@yuna0x0/ink-luau` には、コンパイラ、ランタイム、TypeScript の型宣言が含まれます。Roblox レイヤーは含まれません。

## インストール

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**ソースからインストール** リポジトリで `pnpm pack --out ink.tgz` を実行します。`ink.tgz` をゲームのフォルダーにコピーし、そこで `pnpm add ./ink.tgz` を実行します。

`tsconfig.json` の `compilerOptions` にスコープを追加します。

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Rojo のプロジェクトファイルで、`ReplicatedStorage.rbxts_include` の下に両方のスコープをマップします。

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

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
