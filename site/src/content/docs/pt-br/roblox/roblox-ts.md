---
title: roblox-ts
description: Use o módulo ink em um jogo roblox-ts.
sidebar:
  order: 5
---

O pacote npm `@yuna0x0/ink-luau` contém o compilador, o runtime e as declarações do TypeScript. Ele não contém a camada do Roblox.

## Instalar

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**A partir do código-fonte** Execute `pnpm pack --out ink.tgz` no repositório. Copie `ink.tgz` para a pasta do jogo e execute `pnpm add ./ink.tgz` nela.

Adicione o escopo a `compilerOptions` em `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Mapeie os dois escopos no arquivo de projeto do Rojo, em `ReplicatedStorage.rbxts_include`:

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

- Os arrays começam em 0 no TypeScript, mas o `index` da primeira escolha é 1. Passe `choice.index` para `ChooseChoiceIndex` sem alterá-lo.
- `new ink.Compiler(source).Compile()` compila código-fonte ink. Verifique se o resultado não é `undefined` caso você passe um `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` lê os dois valores de retorno.

Consulte as [declarações](../../reference/roblox-ts/).
