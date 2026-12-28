---
title: roblox-ts
description: Utilisez ink, InkRoblox et InkDebugger depuis TypeScript.
sidebar:
  order: 5
---

[Compilateur et moteur seuls](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Installer

**Dialogues multijoueurs**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Vérifiez `compilerOptions` dans `tsconfig.json`. Conservez les autres chemins de types nécessaires au projet.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Mappez chaque paquet séparément dans Rojo. Ne partagez jamais tout le scope s’il contient InkDebugger.

Si vous utilisez uniquement ink, omettez l’entrée `ink-roblox` dans Rojo.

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
<summary>Débogueur Studio facultatif</summary>

Placez InkDebugger dans ServerScriptService. Utilisez uniquement des données de test.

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

## Migration

| Ancien paquet (≤ 0.2.1) | Nouveau paquet (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. Dans `package.json`, remplacez uniquement les paquets ink utilisés. Choisissez la même version pour tous et lancez `npm install` pour mettre à jour le fichier de verrouillage.
2. Mettez à jour les imports TypeScript et les chemins Rojo en même temps. Si vous partagez tout le dossier `@rbxts`, remplacez ce mappage par une entrée pour chaque paquet partagé, y compris les autres bibliothèques du jeu. Gardez InkDebugger sur le serveur.
3. Retirez `node_modules/@yuna0x0` de `typeRoots` uniquement si aucun autre paquet n’en a besoin. Recompilez avec `npx rbxtsc`.

## Utiliser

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

- Les tableaux commencent à 0 en TypeScript, mais l’`index` du premier choix est 1. Passez `choice.index` tel quel à `ChooseChoiceIndex`.
- `new ink.Compiler(source).Compile()` compile du code source ink. Vérifiez que le résultat n’est pas `undefined` si vous passez un `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` lit les deux valeurs renvoyées.

Voir les [déclarations](../../reference/roblox-ts/).
