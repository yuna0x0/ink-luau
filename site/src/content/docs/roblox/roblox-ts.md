---
title: roblox-ts
description: Use the ink module in a roblox-ts game.
sidebar:
  order: 5
---

The npm package `@yuna0x0/ink-luau` has the compiler, the runtime and TypeScript declarations. It does not have the Roblox layer.

## Install

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**From source** Run `pnpm pack --out ink.tgz` in the repository. Copy `ink.tgz` to your game folder and run `pnpm add ./ink.tgz` there.

Add the scope to `compilerOptions` in `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Map both scopes in the Rojo project file, under `ReplicatedStorage.rbxts_include`:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

## Use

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

- Arrays start at 0 in TypeScript, but the `index` of the first choice is 1. Pass `choice.index` to `ChooseChoiceIndex` unchanged.
- `new ink.Compiler(source).Compile()` compiles ink source. Check that the result is not `undefined` if you pass an `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` reads both return values.

See the [declarations](../../reference/roblox-ts/).
