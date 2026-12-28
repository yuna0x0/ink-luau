---
title: roblox-ts
description: Use ink, InkRoblox and InkDebugger from TypeScript.
sidebar:
  order: 5
---

[For the compiler and runtime alone](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Install

**Multiplayer dialogue**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Check `compilerOptions` in `tsconfig.json`. Keep any other type roots your project needs.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Map each package separately in Rojo. Never share the whole scope when it contains InkDebugger.

For ink alone, omit the `ink-roblox` entry in Rojo.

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
<summary>Optional Studio debugger</summary>

Keep InkDebugger under ServerScriptService. Only use it with test data.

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

## Migration

| Previous package (≤ 0.2.1) | New package (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. In `package.json`, replace only the ink packages you use. Choose one matching version for all of them and run `npm install` to update the lockfile.
2. Update the TypeScript imports and Rojo paths together. Replace any shared mapping of the entire `@rbxts` folder with individual entries for each shared package, including other libraries your game uses. Keep InkDebugger on the server.
3. Remove `node_modules/@yuna0x0` from `typeRoots` only if no other package needs it. Rebuild with `npx rbxtsc`.

## Use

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

- Arrays start at 0 in TypeScript, but the `index` of the first choice is 1. Pass `choice.index` to `ChooseChoiceIndex` unchanged.
- `new ink.Compiler(source).Compile()` compiles ink source. Check that the result is not `undefined` if you pass an `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` reads both return values.

See the [declarations](../../reference/roblox-ts/).
