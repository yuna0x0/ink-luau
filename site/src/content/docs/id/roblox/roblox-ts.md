---
title: roblox-ts
description: Gunakan modul ink dalam game roblox-ts.
sidebar:
  order: 5
---

Paket npm `@yuna0x0/ink-luau` berisi kompiler, runtime, dan deklarasi TypeScript. Paket ini tidak berisi lapisan Roblox.

## Instalasi

Paket ini belum diterbitkan. Jalankan `pnpm pack --out ink.tgz` di salinan repositori, lalu `pnpm add /path/to/ink.tgz` di game Anda.

Tambahkan scope paket ke `compilerOptions` di `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Petakan kedua scope di file proyek Rojo, di bawah `ReplicatedStorage.rbxts_include`:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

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
