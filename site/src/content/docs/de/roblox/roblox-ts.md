---
title: roblox-ts
description: Verwende ink, InkRoblox und InkDebugger mit TypeScript.
sidebar:
  order: 5
---

[Nur Compiler und Runtime](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Installieren

**Mehrspieler-Dialoge**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Füge den Scope zu `compilerOptions` in `tsconfig.json` hinzu:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Ordne jedes Paket in Rojo einzeln zu. Gib nie den gesamten Scope frei, wenn er InkDebugger enthält.

Wenn du nur ink nutzt, lass den Eintrag `ink-roblox` in Rojo weg.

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
<summary>Optionaler Studio-Debugger</summary>

Lege InkDebugger unter ServerScriptService ab. Verwende nur Testdaten.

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

## Verwenden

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

- Arrays beginnen in TypeScript bei 0, aber der `index` der ersten Auswahlmöglichkeit ist 1. Übergib `choice.index` unverändert an `ChooseChoiceIndex`.
- `new ink.Compiler(source).Compile()` kompiliert ink-Quelltext. Prüfe, dass das Ergebnis nicht `undefined` ist, wenn du einen `errorHandler` übergibst.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` liest beide Rückgabewerte.

Siehe die [Deklarationen](../../reference/roblox-ts/).
