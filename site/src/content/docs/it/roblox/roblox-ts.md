---
title: roblox-ts
description: Usa ink, InkRoblox e InkDebugger da TypeScript.
sidebar:
  order: 5
---

[Solo compilatore e runtime](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Installare

**Dialoghi multigiocatore**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Controlla `compilerOptions` in `tsconfig.json`. Mantieni gli altri percorsi dei tipi richiesti dal progetto.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Mappa ogni pacchetto separatamente in Rojo. Non condividere tutto lo scope se contiene InkDebugger.

Se usi solo ink, ometti la voce `ink-roblox` in Rojo.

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
<summary>Debugger opzionale per Studio</summary>

Metti InkDebugger in ServerScriptService. Usa solo dati di prova.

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

## Migrazione

| Pacchetto precedente (≤ 0.2.1) | Nuovo pacchetto (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. In `package.json`, sostituisci solo i pacchetti ink che usi. Scegli la stessa versione per tutti ed esegui `npm install` per aggiornare il file di lock.
2. Aggiorna insieme le importazioni TypeScript e i percorsi Rojo. Se condividi l’intera cartella `@rbxts`, sostituisci la mappatura con una voce per ogni pacchetto condiviso, incluse le altre librerie del gioco. Mantieni InkDebugger sul server.
3. Rimuovi `node_modules/@yuna0x0` da `typeRoots` solo se nessun altro pacchetto ne ha bisogno. Ricompila con `npx rbxtsc`.

## Usare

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

- In TypeScript gli array iniziano da 0, ma l'`index` della prima scelta è 1. Passa `choice.index` a `ChooseChoiceIndex` senza modificarlo.
- `new ink.Compiler(source).Compile()` compila il sorgente ink. Controlla che il risultato non sia `undefined` se passi un `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` legge entrambi i valori restituiti.

Vedi le [dichiarazioni](../../reference/roblox-ts/).
