---
title: roblox-ts
description: Verwende das ink-Modul in einem roblox-ts-Spiel.
sidebar:
  order: 5
---

Das npm-Paket `@yuna0x0/ink-luau` enthält den Compiler, die Runtime und TypeScript-Deklarationen. Die Roblox-Schicht enthält es nicht.

## Installieren

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**Aus dem Quellcode** Führe `pnpm pack --out ink.tgz` im Repository aus. Kopiere `ink.tgz` in deinen Spielordner und führe dort `pnpm add ./ink.tgz` aus.

Füge den Scope zu `compilerOptions` in `tsconfig.json` hinzu:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Trage beide Scopes in der Rojo-Projektdatei unter `ReplicatedStorage.rbxts_include` ein:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

## Verwenden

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

- Arrays beginnen in TypeScript bei 0, aber der `index` der ersten Auswahlmöglichkeit ist 1. Übergib `choice.index` unverändert an `ChooseChoiceIndex`.
- `new ink.Compiler(source).Compile()` kompiliert ink-Quelltext. Prüfe, dass das Ergebnis nicht `undefined` ist, wenn du einen `errorHandler` übergibst.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` liest beide Rückgabewerte.

Siehe die [Deklarationen](../../reference/roblox-ts/).
