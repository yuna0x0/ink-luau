---
title: roblox-ts
description: Usa ink, InkRoblox e InkDebugger desde TypeScript.
sidebar:
  order: 5
---

[Solo el compilador y el entorno de ejecución](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Instalar

**Diálogos multijugador**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Añade el scope a `compilerOptions` en `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Asigna cada paquete por separado en Rojo. No compartas el ámbito completo si contiene InkDebugger.

Si solo usas ink, omite la entrada `ink-roblox` en Rojo.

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
<summary>Depurador opcional de Studio</summary>

Coloca InkDebugger en ServerScriptService. Usa solo datos de prueba.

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

- Los arrays empiezan en 0 en TypeScript, pero el `index` de la primera opción es 1. Pasa `choice.index` a `ChooseChoiceIndex` sin cambiarlo.
- `new ink.Compiler(source).Compile()` compila código fuente de ink. Comprueba que el resultado no sea `undefined` si pasas un `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` lee los dos valores devueltos.

Consulta las [declaraciones](../../reference/roblox-ts/).
