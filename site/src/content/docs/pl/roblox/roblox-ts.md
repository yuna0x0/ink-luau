---
title: roblox-ts
description: Używaj modułu ink w grze roblox-ts.
sidebar:
  order: 5
---

Pakiet npm `@yuna0x0/ink-luau` zawiera kompilator, runtime i deklaracje TypeScript. Nie zawiera warstwy Roblox.

## Instalacja

Pakiet nie jest jeszcze opublikowany. Uruchom `pnpm pack --out ink.tgz` w kopii repozytorium, a potem `pnpm add /path/to/ink.tgz` w swojej grze.

Dodaj zakres (scope) do `compilerOptions` w `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Zmapuj oba zakresy w pliku projektu Rojo, w `ReplicatedStorage.rbxts_include`:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

## Użycie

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

- Tablice w TypeScript zaczynają się od 0, ale `index` pierwszego wyboru to 1. Przekazuj `choice.index` do `ChooseChoiceIndex` bez zmian.
- `new ink.Compiler(source).Compile()` kompiluje źródło ink. Jeśli przekazujesz `errorHandler`, sprawdź, czy wynik nie jest równy `undefined`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` odczytuje obie zwracane wartości.

Zobacz [deklaracje](../../reference/roblox-ts/).
