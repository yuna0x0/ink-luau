---
title: roblox-ts
description: 在 TypeScript 中使用 ink、InkRoblox 和 InkDebugger。
sidebar:
  order: 5
---

[只安裝編譯器和執行階段](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## 安裝

**多人對話**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

檢查 `tsconfig.json` 中的 `compilerOptions`。保留專案需要的其他型別定義路徑。

```json
"typeRoots": ["node_modules/@rbxts"]
```

請在 Rojo 中分別對應每個套件。若範圍內含 InkDebugger，請勿共用整個範圍。

若只使用 ink，請省略 Rojo 中的 `ink-roblox` 項目。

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
<summary>Studio 偵錯工具（選用）</summary>

將 InkDebugger 放在 ServerScriptService 下。請只使用測試資料。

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

## 遷移

| 原套件名稱（≤ 0.2.1） | 新套件名稱（≥ 0.2.2） |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. 在 `package.json` 中，只替換有使用的 ink 套件。為這些套件選擇相同版本，再執行 `npm install` 更新鎖定檔。
2. 同時更新 TypeScript 的匯入陳述式和 Rojo 路徑。如果原本共用整個 `@rbxts` 資料夾，請改為逐一對應要共用的套件，包含遊戲使用的其他程式庫。InkDebugger 只放在伺服器端。
3. 其他套件都不需要 `node_modules/@yuna0x0` 時，才從 `typeRoots` 移除這個路徑。執行 `npx rbxtsc` 重新編譯。

## 使用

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

- TypeScript 的陣列從 0 開始，但第一個選項的 `index` 是 1。請將 `choice.index` 原樣傳給 `ChooseChoiceIndex`。
- `new ink.Compiler(source).Compile()` 會編譯 ink 原始碼。如果你傳入 `errorHandler`，請檢查結果不是 `undefined`。
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` 會讀取兩個傳回值。

請參閱[宣告](../../reference/roblox-ts/)。
