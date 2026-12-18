---
title: roblox-ts
description: TypeScript ile ink, InkRoblox ve InkDebugger kullanın.
sidebar:
  order: 5
---

[Yalnızca derleyici ve çalışma zamanı](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## Kurulum

**Çok oyunculu diyalog**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

Kapsamı (scope) `tsconfig.json` dosyasındaki `compilerOptions` bölümüne ekleyin:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Rojo’da her paketi ayrı eşleyin. InkDebugger içeren kapsamın tamamını paylaşmayın.

Yalnızca ink kullanıyorsanız Rojo’da `ink-roblox` satırını atlayın.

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
<summary>İsteğe bağlı Studio hata ayıklayıcısı</summary>

InkDebugger paketini ServerScriptService altına yerleştirin. Yalnızca test verilerini kullanın.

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
