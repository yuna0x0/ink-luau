---
title: roblox-ts
description: TypeScript ile ink, InkRoblox ve InkDebugger kullanın.
sidebar:
  order: 5
---

[Yalnızca derleyici ve çalışma zamanı](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## Kurulum

**Çok oyunculu diyalog**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

`tsconfig.json` içindeki `compilerOptions` ayarlarını kontrol edin. Projenin ihtiyaç duyduğu diğer tür yollarını koruyun.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Rojo’da her paketi ayrı eşleyin. InkDebugger içeren kapsamın tamamını paylaşmayın.

Yalnızca ink kullanıyorsanız Rojo’da `ink-roblox` satırını atlayın.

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
<summary>İsteğe bağlı Studio hata ayıklayıcısı</summary>

InkDebugger paketini ServerScriptService altına yerleştirin. Yalnızca test verilerini kullanın.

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

## Geçiş

| Eski paket (≤ 0.2.1) | Yeni paket (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. `package.json` içinde yalnızca kullandığınız ink paketlerini değiştirin. Hepsi için aynı sürümü seçin ve kilit dosyasını güncellemek için `npm install` komutunu çalıştırın.
2. TypeScript içe aktarmalarını ve Rojo yollarını birlikte güncelleyin. `@rbxts` klasörünün tamamını paylaşıyorsanız bu eşlemeyi, oyunun diğer kitaplıkları da dahil olmak üzere her paylaşılan paket için ayrı bir girdiyle değiştirin. InkDebugger yalnızca sunucuda kalsın.
3. `node_modules/@yuna0x0` yolunu yalnızca başka bir paket kullanmıyorsa `typeRoots` listesinden kaldırın. `npx rbxtsc` ile yeniden derleyin.

## Kullanım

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

- TypeScript'te diziler 0'dan başlar, ancak ilk seçeneğin `index` değeri 1'dir. `choice.index` değerini `ChooseChoiceIndex` yöntemine değiştirmeden verin.
- `new ink.Compiler(source).Compile()` ink kaynağını derler. Bir `errorHandler` veriyorsanız sonucun `undefined` olmadığını denetleyin.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` döndürülen iki değeri de okur.

Bkz. [bildirimler](../../reference/roblox-ts/).
