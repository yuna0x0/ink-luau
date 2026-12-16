---
title: roblox-ts
description: Utilisez le module ink dans un jeu roblox-ts.
sidebar:
  order: 5
---

Le paquet npm `@yuna0x0/ink-luau` contient le compilateur, le runtime et les déclarations TypeScript. Il ne contient pas la couche Roblox.

## Installer

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**À partir des sources** Exécutez `pnpm pack --out ink.tgz` dans le dépôt. Copiez `ink.tgz` dans le dossier du jeu, puis exécutez-y `pnpm add ./ink.tgz`.

Ajoutez le scope à `compilerOptions` dans `tsconfig.json` :

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Déclarez les deux scopes dans le fichier de projet Rojo, sous `ReplicatedStorage.rbxts_include` :

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

## Utiliser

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

- Les tableaux commencent à 0 en TypeScript, mais l’`index` du premier choix est 1. Passez `choice.index` tel quel à `ChooseChoiceIndex`.
- `new ink.Compiler(source).Compile()` compile du code source ink. Vérifiez que le résultat n’est pas `undefined` si vous passez un `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` lit les deux valeurs renvoyées.

Voir les [déclarations](../../reference/roblox-ts/).
