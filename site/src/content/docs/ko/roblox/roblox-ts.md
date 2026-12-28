---
title: roblox-ts
description: TypeScript에서 ink, InkRoblox, InkDebugger를 사용하세요.
sidebar:
  order: 5
---

[컴파일러와 런타임만 설치](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## 설치

**멀티플레이어 대화**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

`tsconfig.json`에서 `compilerOptions`를 확인하세요. 프로젝트에 필요한 다른 타입 경로는 유지하세요.

```json
"typeRoots": ["node_modules/@rbxts"]
```

Rojo에서 패키지별로 경로를 지정하세요. InkDebugger가 포함된 범위 전체를 공유하지 마세요.

ink만 사용한다면 Rojo에서 `ink-roblox` 항목을 빼세요.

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
<summary>Studio 디버거(선택 사항)</summary>

InkDebugger를 ServerScriptService 아래에 두고 테스트 데이터만 사용하세요.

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

## 마이그레이션

| 기존 패키지 (≤ 0.2.1) | 새 패키지 (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. `package.json`에서 사용 중인 ink 패키지만 교체하세요. 모두 같은 버전으로 맞추고 `npm install`을 실행해 잠금 파일을 업데이트하세요.
2. TypeScript 가져오기 구문과 Rojo 경로를 함께 업데이트하세요. `@rbxts` 폴더 전체를 공유하고 있다면 게임에 쓰이는 다른 라이브러리까지 포함해 공유할 패키지마다 별도 경로를 지정하세요. InkDebugger는 서버에만 두세요.
3. 다른 패키지에서 사용하지 않는 경우에만 `typeRoots`에서 `node_modules/@yuna0x0`를 제거하세요. `npx rbxtsc`로 다시 빌드하세요.

## 사용법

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

- TypeScript의 배열은 0부터 시작하지만 첫 번째 선택지의 `index`는 1입니다. `choice.index`를 그대로 `ChooseChoiceIndex`에 전달하세요.
- `new ink.Compiler(source).Compile()`은 ink 소스를 컴파일합니다. `errorHandler`를 전달한다면 결과가 `undefined`가 아닌지 확인하세요.
- `const [result, text] = story.EvaluateFunction("add", 1, 2)`로 두 반환값을 모두 읽습니다.

[선언](../../reference/roblox-ts/)을 참고하세요.
