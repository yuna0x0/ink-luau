---
title: roblox-ts
description: Use ink, InkRoblox and InkDebugger from TypeScript.
sidebar:
  order: 5
---

[For the compiler and runtime alone](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Install

**Multiplayer dialogue**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Add the scope to `compilerOptions` in `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Map each package separately in Rojo. Never share the whole scope when it contains InkDebugger.

For ink alone, omit the `ink-roblox` entry in Rojo.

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
<summary>Optional Studio debugger</summary>

Keep InkDebugger under ServerScriptService. Only use it with test data.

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
