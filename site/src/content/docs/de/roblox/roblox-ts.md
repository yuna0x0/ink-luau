---
title: roblox-ts
description: Verwende ink, InkRoblox und InkDebugger mit TypeScript.
sidebar:
  order: 5
---

[Nur Compiler und Runtime](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Installieren

**Mehrspieler-Dialoge**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Prüfe `compilerOptions` in `tsconfig.json`. Behalte alle weiteren Typverzeichnisse, die dein Projekt braucht.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Ordne jedes Paket in Rojo einzeln zu. Gib nie den gesamten Scope frei, wenn er InkDebugger enthält.

Wenn du nur ink nutzt, lass den Eintrag `ink-roblox` in Rojo weg.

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
<summary>Optionaler Studio-Debugger</summary>

Lege InkDebugger unter ServerScriptService ab. Verwende nur Testdaten.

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

| Bisheriges Paket (≤ 0.2.1) | Neues Paket (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. Ersetze in `package.json` nur die ink-Pakete, die du verwendest. Wähle für alle dieselbe Version und aktualisiere die Lockdatei mit `npm install`.
2. Aktualisiere die TypeScript-Importe und Rojo-Pfade zusammen. Ersetze die Zuordnung des gesamten Ordners `@rbxts` im gemeinsamen Speicher durch einzelne Einträge für alle gemeinsam genutzten Pakete, auch für andere Bibliotheken deines Spiels. InkDebugger bleibt auf dem Server.
3. Entferne `node_modules/@yuna0x0` nur dann aus `typeRoots`, wenn kein anderes Paket den Pfad braucht. Kompiliere das Projekt erneut mit `npx rbxtsc`.

## Verwenden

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

- Arrays beginnen in TypeScript bei 0, aber der `index` der ersten Auswahlmöglichkeit ist 1. Übergib `choice.index` unverändert an `ChooseChoiceIndex`.
- `new ink.Compiler(source).Compile()` kompiliert ink-Quelltext. Prüfe, dass das Ergebnis nicht `undefined` ist, wenn du einen `errorHandler` übergibst.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` liest beide Rückgabewerte.

Siehe die [Deklarationen](../../reference/roblox-ts/).
