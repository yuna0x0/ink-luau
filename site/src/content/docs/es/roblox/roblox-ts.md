---
title: roblox-ts
description: Usa ink, InkRoblox e InkDebugger desde TypeScript.
sidebar:
  order: 5
---

[Solo el compilador y el entorno de ejecución](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Instalar

**Diálogos multijugador**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Revisa `compilerOptions` en `tsconfig.json`. Conserva las demás rutas de tipos que necesite tu proyecto.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Asigna cada paquete por separado en Rojo. No compartas el ámbito completo si contiene InkDebugger.

Si solo usas ink, omite la entrada `ink-roblox` en Rojo.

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
<summary>Depurador opcional de Studio</summary>

Coloca InkDebugger en ServerScriptService. Usa solo datos de prueba.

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

## Migración

| Paquete anterior (≤ 0.2.1) | Paquete nuevo (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. En `package.json`, sustituye solo los paquetes de ink que uses. Elige la misma versión para todos y ejecuta `npm install` para actualizar el archivo de bloqueo.
2. Actualiza a la vez las importaciones de TypeScript y las rutas de Rojo. Si compartes toda la carpeta `@rbxts`, sustituye esa asignación por una entrada para cada paquete compartido, incluidas las demás bibliotecas del juego. Mantén InkDebugger en el servidor.
3. Quita `node_modules/@yuna0x0` de `typeRoots` solo si ningún otro paquete lo necesita. Vuelve a compilar con `npx rbxtsc`.

## Usar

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

- Los arrays empiezan en 0 en TypeScript, pero el `index` de la primera opción es 1. Pasa `choice.index` a `ChooseChoiceIndex` sin cambiarlo.
- `new ink.Compiler(source).Compile()` compila código fuente de ink. Comprueba que el resultado no sea `undefined` si pasas un `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` lee los dos valores devueltos.

Consulta las [declaraciones](../../reference/roblox-ts/).
