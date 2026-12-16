---
title: Roblox 게임
description: 플레이어마다 서버에서 스토리를 실행하고 클라이언트에 표시합니다.
sidebar:
  order: 2
---

`InkRoblox`는 서버에서 플레이어마다 스토리를 실행합니다. 클라이언트는 현재 턴의 줄과 선택지를 받고, 고른 선택지를 다시 보냅니다. `rojo build roblox.project.json -o InkRoblox.rbxm`으로 모델을 빌드해 `ReplicatedStorage`에 넣으세요.

## 서버

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Studio 플러그인으로 저장한 프로젝트 또는 컴파일된 스토리의 JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- knot `captain`에서 시작합니다
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup`은 플레이어마다 실행됩니다. 함수 바인딩과 관찰자 등록은 여기에서 하세요. 모든 옵션은 [API 레퍼런스](../../reference/server/#options)에 있습니다.

## 클라이언트

```luau
local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)

local client
local view = DialogueView.new({
	parent = game:GetService("Players").LocalPlayer.PlayerGui,
	onChoose = function(index)
		client:Choose(index)
	end,
})
client = Client.new({
	onTurn = function(turn)
		view:Show(turn)
	end,
	onStop = function()
		view:Hide()
	end,
})
```

[`DialogueView`](../dialogue/)는 예시 인터페이스입니다. 직접 만든 인터페이스를 사용하려면 `turn.lines`와 `turn.choices`를 그 안에 표시하세요.

## 턴

턴은 다음 선택지까지, 또는 콘텐츠의 끝까지 이어지는 모든 줄입니다. 대화는 선택지가 없는 턴으로 끝납니다. 경로 없이 `server:Start`를 호출하면 스토리는 멈췄던 곳에서 이어집니다.

턴 사이에 스토리를 변경하려면 `onTurn` 등에서 `server:GetStory(player)`를 사용하세요.

```luau
server:GetStory(player).variablesState.trips = 3
```

## 저장 데이터

각 플레이어의 스토리를 보관하려면 데이터 스토어를 전달하세요.

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

서버는 1분마다, 플레이어가 나갈 때, 서버가 종료될 때 저장합니다. 플레이어가 한 서버에 있는 동안 다른 서버는 같은 저장 데이터를 불러올 수 없습니다. `server:Save(player)`는 즉시 저장합니다.

## 제한과 검사

- 컴파일된 스토리와 상태는 서버에 남습니다. 클라이언트는 턴 번호와 선택지 인덱스만 보낼 수 있습니다. 평균 초당 최대 5번 보낼 수 있고, 짧은 시간에 연달아서는 10번까지 보낼 수 있습니다.
- 모든 스토리를 합쳐 프레임당 최대 약 4밀리초를 사용합니다.
- 턴은 처리 시간이 2초가 되거나 500줄에 이르면 멈춥니다. 그러면 스토리는 마지막 턴으로 돌아가고 `onError`가 이유를 받습니다.
- 플레이어가 입력한 텍스트는 스토리가 다른 플레이어에게 표시하기 전에 Roblox의 텍스트 필터를 거쳐야 합니다.

## 예제

예제 플레이스에는 캐릭터 두 명, 상점, 배낭에 들어가는 아이템, 타자 소리, 화자를 따라가는 카메라가 있습니다.

```sh
rojo build example.project.json -o example.rbxl
```

Studio에서 열고 Play를 누르세요. 스크립트는 [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example) 폴더에 있습니다.
