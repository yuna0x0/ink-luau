---
title: roblox-ts
description: Korzystaj z ink, InkRoblox i InkDebugger w TypeScript.
sidebar:
  order: 5
---

[Tylko kompilator i środowisko wykonawcze](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Instalacja

**Dialogi wieloosobowe**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Sprawdź `compilerOptions` w pliku `tsconfig.json`. Zachowaj pozostałe ścieżki typów potrzebne w projekcie.

```json
"typeRoots": ["node_modules/@rbxts"]
```

W Rojo przypisz każdy pakiet osobno. Nie udostępniaj całego zakresu, jeśli zawiera InkDebugger.

Jeśli używasz tylko ink, pomiń wpis `ink-roblox` w Rojo.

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
<summary>Opcjonalny debugger Studio</summary>

Umieść InkDebugger w ServerScriptService. Używaj tylko danych testowych.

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

## Migracja

| Poprzedni pakiet (≤ 0.2.1) | Nowy pakiet (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. W pliku `package.json` zastąp tylko używane pakiety ink. Wybierz tę samą wersję dla wszystkich pakietów ink i uruchom `npm install`, aby zaktualizować plik blokady.
2. Zmień jednocześnie importy TypeScript i ścieżki Rojo. Jeśli udostępniasz cały folder `@rbxts`, zastąp to mapowanie osobnymi wpisami dla każdego udostępnianego pakietu, w tym innych bibliotek gry. InkDebugger pozostaw na serwerze.
3. Usuń `node_modules/@yuna0x0` z `typeRoots` tylko wtedy, gdy żaden inny pakiet nie wymaga tej ścieżki. Skompiluj projekt ponownie za pomocą `npx rbxtsc`.

## Użycie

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

- Tablice w TypeScript zaczynają się od 0, ale `index` pierwszego wyboru to 1. Przekazuj `choice.index` do `ChooseChoiceIndex` bez zmian.
- `new ink.Compiler(source).Compile()` kompiluje źródło ink. Jeśli przekazujesz `errorHandler`, sprawdź, czy wynik nie jest równy `undefined`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` odczytuje obie zwracane wartości.

Zobacz [deklaracje](../../reference/roblox-ts/).
