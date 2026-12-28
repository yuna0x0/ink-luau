---
title: roblox-ts
description: Use ink, InkRoblox e InkDebugger em TypeScript.
sidebar:
  order: 5
---

[Apenas compilador e runtime](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Instalar

**Diálogo multijogador**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Confira `compilerOptions` em `tsconfig.json`. Mantenha os outros caminhos de tipos necessários ao projeto.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Mapeie cada pacote separadamente no Rojo. Nunca compartilhe o escopo inteiro se ele contiver InkDebugger.

Se usar apenas ink, omita a entrada `ink-roblox` no Rojo.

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
<summary>Depurador opcional do Studio</summary>

Coloque InkDebugger em ServerScriptService. Use apenas dados de teste.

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

## Migração

| Pacote anterior (≤ 0.2.1) | Novo pacote (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. Em `package.json`, substitua apenas os pacotes ink que você usa. Escolha a mesma versão para todos e execute `npm install` para atualizar o arquivo de bloqueio.
2. Atualize as importações do TypeScript e os caminhos do Rojo ao mesmo tempo. Se a pasta `@rbxts` inteira estiver compartilhada, substitua esse mapeamento por uma entrada para cada pacote compartilhado, incluindo as outras bibliotecas do jogo. Mantenha o InkDebugger no servidor.
3. Remova `node_modules/@yuna0x0` de `typeRoots` apenas se nenhum outro pacote precisar desse caminho. Recompile com `npx rbxtsc`.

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

- Os arrays começam em 0 no TypeScript, mas o `index` da primeira escolha é 1. Passe `choice.index` para `ChooseChoiceIndex` sem alterá-lo.
- `new ink.Compiler(source).Compile()` compila código-fonte ink. Verifique se o resultado não é `undefined` caso você passe um `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` lê os dois valores de retorno.

Consulte as [declarações](../../reference/roblox-ts/).
