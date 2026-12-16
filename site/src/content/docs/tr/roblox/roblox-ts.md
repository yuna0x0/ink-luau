---
title: roblox-ts
description: ink modülünü bir roblox-ts oyununda kullanın.
sidebar:
  order: 5
---

`@yuna0x0/ink-luau` npm paketi derleyiciyi, çalışma zamanını ve TypeScript bildirimlerini içerir. Roblox katmanını içermez.

## Kurulum

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**Kaynak koddan kurulum** Depoda `pnpm pack --out ink.tgz` komutunu çalıştırın. `ink.tgz` dosyasını oyun klasörüne kopyalayın ve orada `pnpm add ./ink.tgz` komutunu çalıştırın.

Kapsamı (scope) `tsconfig.json` dosyasındaki `compilerOptions` bölümüne ekleyin:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Rojo proje dosyasında, `ReplicatedStorage.rbxts_include` altında her iki kapsamı da eşleyin:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

## Kullanım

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

- TypeScript'te diziler 0'dan başlar, ancak ilk seçeneğin `index` değeri 1'dir. `choice.index` değerini `ChooseChoiceIndex` yöntemine değiştirmeden verin.
- `new ink.Compiler(source).Compile()` ink kaynağını derler. Bir `errorHandler` veriyorsanız sonucun `undefined` olmadığını denetleyin.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` döndürülen iki değeri de okur.

Bkz. [bildirimler](../../reference/roblox-ts/).
