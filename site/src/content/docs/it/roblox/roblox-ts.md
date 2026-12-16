---
title: roblox-ts
description: Usa il modulo ink in un gioco roblox-ts.
sidebar:
  order: 5
---

Il pacchetto npm `@yuna0x0/ink-luau` contiene il compilatore, il runtime e le dichiarazioni TypeScript. Non contiene il livello Roblox.

## Installare

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**Dal codice sorgente** Esegui `pnpm pack --out ink.tgz` nel repository. Copia `ink.tgz` nella cartella del gioco ed esegui `pnpm add ./ink.tgz` in quella cartella.

Aggiungi lo scope a `compilerOptions` in `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Mappa entrambi gli scope nel file di progetto Rojo, sotto `ReplicatedStorage.rbxts_include`:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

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
