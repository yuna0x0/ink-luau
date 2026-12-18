---
title: roblox-ts
description: Use ink, InkRoblox e InkDebugger em TypeScript.
sidebar:
  order: 5
---

[Apenas compilador e runtime](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Instalar

**Diálogo multijogador**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Adicione o escopo a `compilerOptions` em `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Mapeie cada pacote separadamente no Rojo. Nunca compartilhe o escopo inteiro se ele contiver InkDebugger.

Se usar apenas ink, omita a entrada `ink-roblox` no Rojo.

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
<summary>Depurador opcional do Studio</summary>

Coloque InkDebugger em ServerScriptService. Use apenas dados de teste.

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

## Usar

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

- Os arrays começam em 0 no TypeScript, mas o `index` da primeira escolha é 1. Passe `choice.index` para `ChooseChoiceIndex` sem alterá-lo.
- `new ink.Compiler(source).Compile()` compila código-fonte ink. Verifique se o resultado não é `undefined` caso você passe um `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` lê os dois valores de retorno.

Consulte as [declarações](../../reference/roblox-ts/).
