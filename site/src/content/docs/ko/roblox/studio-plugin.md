---
title: Studio 플러그인
description: Roblox Studio에서 ink 스토리를 작성하고, 미리 보고, 저장합니다.
sidebar:
  order: 1
---

## 설치

1. `rojo build plugin.project.json -o InkStudio.rbxm`으로 플러그인을 빌드합니다.
2. `InkStudio.rbxm`을 Studio의 로컬 Plugins 폴더에 복사하고 Studio를 다시 시작합니다.
3. 편집 모드에서 Plugins 도구 모음의 **ink**를 엽니다.

## 스토리 작성하기

- 예제를 사용해 보거나, **새로 만들기**를 클릭해 새 스토리를 만들거나, **가져오기**를 클릭해 UTF-8 형식의 `.ink` 파일을 선택하세요. 메인 파일과 포함되는 파일을 모두 함께 선택하세요. 폴더가 달라도 파일 이름은 겹치지 않아야 합니다.
- 플러그인은 `main.ink`가 있으면 이 파일에서, 없으면 첫 번째 파일에서 시작합니다. 변경하려면 탭을 선택하고 **메인으로 설정**을 클릭하세요.
- 탭은 열려 있는 파일입니다. **×**를 클릭하면 탭이 닫히고 파일은 프로젝트에 남습니다. 탭 앞의 목록 버튼은 프로젝트의 모든 파일을 표시합니다. 거기에서 파일을 열거나 **이름 변경** 또는 **삭제**를 클릭하세요. 탭을 두 번 클릭해도 파일 이름을 바꿀 수 있습니다. 삭제한 파일은 저장할 때 플레이스에서 사라집니다.
- **+**를 클릭하면 파일이 추가되고 메인 파일에 `INCLUDE` 줄이 들어갑니다. 파일 이름을 바꾸거나 파일을 삭제하면 그 파일을 포함하는 줄도 바뀝니다. 메인 파일은 삭제할 수 없습니다.
- 제안을 클릭하면 삽입되고, 아래쪽의 메시지를 클릭하면 해당 줄로 이동합니다. 커서의 줄과 열은 아래쪽 모서리에 표시됩니다.

## 미리 보기

미리 보기는 입력을 잠시 멈추면 갱신되며, 그때까지 고른 선택지를 유지합니다.

- **플레이**에서 시작할 knot이나 stitch를 고릅니다.
- **뒤로**를 누르면 이전 선택지로 돌아갑니다.
- **상태**를 누르면 변수가 표시됩니다.

미리 보기에는 게임의 함수가 없습니다. `EXTERNAL` 함수는 [ink의 대체 함수](../../guides/game/#external-functions)를 사용합니다.

## 저장

스토리가 컴파일되면 **저장**을 클릭한 다음 Studio에서 플레이스를 저장하세요. 그전까지 변경 사항은 메모리에만 있습니다. 가져온 원본 파일은 변경되지 않습니다.

프로젝트는 Explorer의 `ServerStorage.InkStories` 아래에 있습니다. 파일을 더블 클릭하면 ink 편집기에서 열립니다. 이 파일들은 코드가 없는 모듈 스크립트이므로, 플러그인이 스크립트를 추가하도록 허용할지 Studio에서 물을 수 있습니다. 키로 편집기를 열려면 **File > Customize Shortcuts**에서 **ink 편집기 열기**에 키를 지정하세요.

## 게임에서 스토리 사용하기

`Stories.read`는 프로젝트의 컴파일된 스토리를 반환합니다. 이 값은 [`Server`](../games/)나 `ink.Story.new`에 사용합니다.

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## 언어

플러그인은 Studio의 언어(**File > Studio Settings**, **Language**)를 사용합니다. 지원하는 언어는 독일어, 영어, 스페인어, 프랑스어, 인도네시아어, 이탈리아어, 일본어, 한국어, 폴란드어, 브라질 포르투갈어, 태국어, 튀르키예어, 베트남어, 중국어 간체와 번체입니다. 다른 언어에서는 영어로 표시됩니다. 언어를 변경한 뒤에는 Studio를 다시 시작하세요. ink 컴파일러의 메시지는 영어로 표시됩니다.
