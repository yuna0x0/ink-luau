---
title: roblox-ts
description: Utilisez ink, InkRoblox et InkDebugger depuis TypeScript.
sidebar:
  order: 5
---

[Compilateur et moteur seuls](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Installer

**Dialogues multijoueurs**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Ajoutez le scope à `compilerOptions` dans `tsconfig.json` :

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Mappez chaque paquet séparément dans Rojo. Ne partagez jamais tout le scope s’il contient InkDebugger.

Si vous utilisez uniquement ink, omettez l’entrée `ink-roblox` dans Rojo.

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
<summary>Débogueur Studio facultatif</summary>

Placez InkDebugger dans ServerScriptService. Utilisez uniquement des données de test.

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
