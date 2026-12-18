---
title: roblox-ts
description: Usa ink, InkRoblox e InkDebugger da TypeScript.
sidebar:
  order: 5
---

[Solo compilatore e runtime](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Installare

**Dialoghi multigiocatore**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Aggiungi lo scope a `compilerOptions` in `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Mappa ogni pacchetto separatamente in Rojo. Non condividere tutto lo scope se contiene InkDebugger.

Se usi solo ink, ometti la voce `ink-roblox` in Rojo.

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
<summary>Debugger opzionale per Studio</summary>

Metti InkDebugger in ServerScriptService. Usa solo dati di prova.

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

## Usare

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

- In TypeScript gli array iniziano da 0, ma l'`index` della prima scelta è 1. Passa `choice.index` a `ChooseChoiceIndex` senza modificarlo.
- `new ink.Compiler(source).Compile()` compila il sorgente ink. Controlla che il risultato non sia `undefined` se passi un `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` legge entrambi i valori restituiti.

Vedi le [dichiarazioni](../../reference/roblox-ts/).
