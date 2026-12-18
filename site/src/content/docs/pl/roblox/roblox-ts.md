---
title: roblox-ts
description: Korzystaj z ink, InkRoblox i InkDebugger w TypeScript.
sidebar:
  order: 5
---

[Tylko kompilator i środowisko wykonawcze](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Instalacja

**Dialogi wieloosobowe**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Dodaj zakres (scope) do `compilerOptions` w `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

W Rojo przypisz każdy pakiet osobno. Nie udostępniaj całego zakresu, jeśli zawiera InkDebugger.

Jeśli używasz tylko ink, pomiń wpis `ink-roblox` w Rojo.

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
<summary>Opcjonalny debugger Studio</summary>

Umieść InkDebugger w ServerScriptService. Używaj tylko danych testowych.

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
