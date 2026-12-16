---
title: roblox-ts
description: roblox-ts 게임에서 ink 모듈을 사용합니다.
sidebar:
  order: 5
---

npm 패키지 `@yuna0x0/ink-luau`에는 컴파일러, 런타임, TypeScript 선언이 들어 있습니다. Roblox 레이어는 들어 있지 않습니다.

## 설치

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

**소스에서 설치** 저장소에서 `pnpm pack --out ink.tgz` 명령을 실행하세요. 게임 폴더에 `ink.tgz` 파일을 복사한 뒤 그곳에서 `pnpm add ./ink.tgz` 명령을 실행하세요.

`tsconfig.json`의 `compilerOptions`에 스코프를 추가하세요.

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

Rojo 프로젝트 파일의 `ReplicatedStorage.rbxts_include` 아래에 두 스코프를 매핑하세요.

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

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
