---
title: roblox-ts
description: Gunakan ink, InkRoblox, dan InkDebugger dari TypeScript.
sidebar:
  order: 5
---

[Hanya kompiler dan runtime](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Instalasi

**Dialog multipemain**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Tambahkan scope paket ke `compilerOptions` di `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Petakan setiap paket secara terpisah di Rojo. Jangan bagikan seluruh cakupan jika berisi InkDebugger.

Jika hanya memakai ink, abaikan entri `ink-roblox` di Rojo.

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
<summary>Debugger Studio opsional</summary>

Tempatkan InkDebugger di ServerScriptService. Gunakan data uji saja.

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

## Penggunaan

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

- Array dimulai dari 0 di TypeScript, tetapi `index` pilihan pertama adalah 1. Berikan `choice.index` ke `ChooseChoiceIndex` tanpa diubah.
- `new ink.Compiler(source).Compile()` mengompilasi sumber ink. Periksa bahwa hasilnya bukan `undefined` jika Anda memberikan `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` membaca kedua nilai yang dikembalikan.

Lihat [deklarasinya](../../reference/roblox-ts/).
