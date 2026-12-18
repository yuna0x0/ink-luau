---
title: roblox-ts
description: TypeScript에서 ink, InkRoblox, InkDebugger를 사용하세요.
sidebar:
  order: 5
---

[컴파일러와 런타임만 설치](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## 설치

**멀티플레이어 대화**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

`tsconfig.json`의 `compilerOptions`에 스코프를 추가하세요.

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Rojo에서 패키지별로 경로를 지정하세요. InkDebugger가 포함된 범위 전체를 공유하지 마세요.

ink만 사용한다면 Rojo에서 `ink-roblox` 항목을 빼세요.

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
<summary>Studio 디버거(선택 사항)</summary>

InkDebugger를 ServerScriptService 아래에 두고 테스트 데이터만 사용하세요.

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

## 사용법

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

- TypeScript의 배열은 0부터 시작하지만 첫 번째 선택지의 `index`는 1입니다. `choice.index`를 그대로 `ChooseChoiceIndex`에 전달하세요.
- `new ink.Compiler(source).Compile()`은 ink 소스를 컴파일합니다. `errorHandler`를 전달한다면 결과가 `undefined`가 아닌지 확인하세요.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)`로 두 반환값을 모두 읽습니다.

[선언](../../reference/roblox-ts/)을 참고하세요.
