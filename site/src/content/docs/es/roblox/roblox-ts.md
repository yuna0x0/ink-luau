---
title: roblox-ts
description: Usa el módulo ink en un juego de roblox-ts.
sidebar:
  order: 5
---

El paquete de npm `@yuna0x0/ink-luau` contiene el compilador, el runtime y las declaraciones de TypeScript. No contiene la capa de Roblox.

## Instalar

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**Desde el código fuente** Ejecuta `pnpm pack --out ink.tgz` en el repositorio. Copia `ink.tgz` en la carpeta del juego y ejecuta `pnpm add ./ink.tgz` allí.

Añade el scope a `compilerOptions` en `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Asigna los dos scopes en el archivo de proyecto de Rojo, dentro de `ReplicatedStorage.rbxts_include`:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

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
