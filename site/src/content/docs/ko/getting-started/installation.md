---
title: 설치
description: Roblox 게임이나 Luau 프로젝트에 ink-luau를 추가합니다.
sidebar:
  order: 2
---

Studio에서 스토리를 작성하고 미리 보려면 Roblox Creator Store 또는 로컬 파일에서 [에디터를 설치하세요](../../roblox/studio-plugin/#install). 컴파일러, 런타임 및 게임 모듈을 사용하려면 [저장소](https://github.com/yuna0x0/ink-luau)를 복제하세요.

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## 컴파일러 및 런타임

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.1.0"
```

```sh
wally install
```

[pesde](https://pesde.dev/packages/yuna0x0/ink)

```sh
pesde add yuna0x0/ink
pesde install
```

## Luau, Lune 등

`src` 폴더를 프로젝트에 복사하고 이름을 `ink`로 바꾸세요.

```luau
local ink = require("./ink")
```

## Roblox

모델은 [Rojo](https://rojo.space)로 빌드합니다. Rojo는 저장소의 다른 도구와 함께 [Rokit](https://github.com/rojo-rbx/rokit)으로 설치합니다.

```sh
rokit install
```

| 모델 | 명령 | 위치 |
| --- | --- | --- |
| ink 모듈 | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox(ink 모듈 포함) | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| Studio 플러그인 | `rojo build plugin.project.json -o InkStudio.rbxm` | Studio의 로컬 Plugins 폴더 |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

Rojo 프로젝트에서는 `$path`로 `src` 폴더를 가리킬 수도 있습니다.

## roblox-ts

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

[roblox-ts](../../roblox/roblox-ts/)를 참고하세요.
