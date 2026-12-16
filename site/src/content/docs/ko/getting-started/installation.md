---
title: 설치
description: Roblox 게임이나 Luau 프로젝트에 ink-luau를 추가합니다.
sidebar:
  order: 2
---

이 프로젝트는 아직 릴리스가 없으므로 [저장소](https://github.com/yuna0x0/ink-luau)의 복사본에서 설치합니다.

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

[roblox-ts](../../roblox/roblox-ts/)를 참고하세요.
