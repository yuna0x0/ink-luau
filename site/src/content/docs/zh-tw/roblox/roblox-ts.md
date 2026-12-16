---
title: roblox-ts
description: 在 roblox-ts 遊戲中使用 ink 模組。
sidebar:
  order: 5
---

npm 套件 `@yuna0x0/ink-luau` 包含編譯器、執行階段與 TypeScript 宣告。它不包含 Roblox 整合層。

## 安裝

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**從原始碼安裝** 在儲存庫中執行 `pnpm pack --out ink.tgz`。將 `ink.tgz` 複製到遊戲資料夾，再於該資料夾執行 `pnpm add ./ink.tgz`。

在 `tsconfig.json` 的 `compilerOptions` 中加入這個 scope：

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

在 Rojo 專案檔的 `ReplicatedStorage.rbxts_include` 底下，對應這兩個 scope：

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

- TypeScript 的陣列從 0 開始，但第一個選項的 `index` 是 1。請將 `choice.index` 原樣傳給 `ChooseChoiceIndex`。
- `new ink.Compiler(source).Compile()` 會編譯 ink 原始碼。如果你傳入 `errorHandler`，請檢查結果不是 `undefined`。
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` 會讀取兩個傳回值。

請參閱[宣告](../../reference/roblox-ts/)。
