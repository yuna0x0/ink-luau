---
title: roblox-ts
description: Gunakan ink, InkRoblox, dan InkDebugger dari TypeScript.
sidebar:
  order: 5
---

[Hanya kompiler dan runtime](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Instalasi

**Dialog multipemain**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

Periksa `compilerOptions` di `tsconfig.json`. Pertahankan jalur tipe lain yang diperlukan proyek.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Petakan setiap paket secara terpisah di Rojo. Jangan bagikan seluruh cakupan jika berisi InkDebugger.

Jika hanya memakai ink, abaikan entri `ink-roblox` di Rojo.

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
<summary>Debugger Studio opsional</summary>

Tempatkan InkDebugger di ServerScriptService. Gunakan data uji saja.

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

## Migrasi

| Paket lama (≤ 0.2.1) | Paket baru (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. Di `package.json`, ganti hanya paket ink yang digunakan. Pilih versi yang sama untuk semuanya dan jalankan `npm install` untuk memperbarui berkas kunci.
2. Perbarui impor TypeScript dan jalur Rojo bersamaan. Jika seluruh folder `@rbxts` dibagikan, ganti pemetaannya dengan entri terpisah untuk setiap paket yang dibagikan, termasuk pustaka lain dalam gim. Simpan InkDebugger di server.
3. Hapus `node_modules/@yuna0x0` dari `typeRoots` hanya jika tidak dibutuhkan paket lain. Kompilasi ulang dengan `npx rbxtsc`.

## Penggunaan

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

- Array dimulai dari 0 di TypeScript, tetapi `index` pilihan pertama adalah 1. Berikan `choice.index` ke `ChooseChoiceIndex` tanpa diubah.
- `new ink.Compiler(source).Compile()` mengompilasi sumber ink. Periksa bahwa hasilnya bukan `undefined` jika Anda memberikan `errorHandler`.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` membaca kedua nilai yang dikembalikan.

Lihat [deklarasinya](../../reference/roblox-ts/).
