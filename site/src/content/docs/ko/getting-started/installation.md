---
title: 설치
description: Roblox 게임이나 Luau 프로젝트에 ink-luau를 추가합니다.
sidebar:
  order: 2
---

[첫 NPC와 대화해 보세요](../../roblox/studio-plugin/#talk-to-your-first-npc)

Studio에서 스토리를 작성하고 미리 보려면 Roblox Creator Store 또는 로컬 파일에서 [에디터를 설치하세요](../../roblox/studio-plugin/#install).

- [ink 모듈 (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox(ink 모듈 포함) (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [Studio 플러그인 (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## 멀티플레이어 대화

패키지 관리자 하나를 선택하세요. InkRoblox가 ink도 설치합니다. 프로젝트 파일에서 버전을 변경하세요. InkStudio는 이 패키지를 수정하지 않습니다.

<details>
<summary>Wally</summary>

```toml
[dependencies]
InkRoblox = "yuna0x0/ink-roblox@0.2.2"
```

```sh
wally install
```

`Packages` → `ReplicatedStorage.Packages`

</details>

<details>
<summary>pesde</summary>

[Rojo](https://docs.pesde.dev/guides/roblox/) → `pesde init` → `roblox` → `pesde/scripts_rojo`

```sh
pesde add yuna0x0/ink_roblox --alias InkRoblox
pesde install
```

`roblox_packages` → `ReplicatedStorage.Packages`

</details>

[npm (roblox-ts)](../../roblox/roblox-ts/)

직접 작성한 스크립트에서는 아래처럼 불러오세요. 스타터는 Studio 모델을 사용합니다.

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>Studio 디버거(선택 사항)</summary>

InkDebugger를 ServerScriptService 아래에 두고 테스트 데이터만 사용하세요.

**Studio**

[InkDebugger.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkDebugger.rbxm) → `ServerScriptService`

**Wally**

```toml
[server-dependencies]
InkDebugger = "yuna0x0/ink-debugger@0.2.2"
```

```sh
wally install
```

`ServerPackages` → `ServerScriptService.ServerPackages`

**pesde**

```sh
pesde add yuna0x0/ink_debugger --target roblox_server --alias InkDebugger
pesde install
```

`roblox_server_packages` → `ServerScriptService.ServerPackages`

```luau
if game:GetService("RunService"):IsStudio() then
    local scripts = game:GetService("ServerScriptService")
    local InkDebugger = require(scripts.ServerPackages.InkDebugger)
    InkDebugger.attach(server, "View")
end
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## 컴파일러 및 런타임

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.2.2"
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

`modules/ink/src` 폴더를 프로젝트에 복사하고 이름을 `ink`로 바꾸세요.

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

Rojo 프로젝트에서는 `$path`로 `modules/ink/src` 폴더를 가리킬 수도 있습니다.

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

[roblox-ts](../../roblox/roblox-ts/)를 참고하세요.
