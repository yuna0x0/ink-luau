---
title: 첫 스토리
description: 스토리를 컴파일하고, 줄을 출력하고, 선택지를 고릅니다.
sidebar:
  order: 3
---

이 프로그램은 스토리를 컴파일하고 끝까지 플레이합니다. 항상 첫 번째 선택지를 고릅니다.

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- 소스가 올바르지 않으면 오류가 발생합니다
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

출력은 다음과 같습니다.

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

모든 스토리는 다음 루프로 플레이합니다.

1. [`canContinue`](../../reference/story/#cancontinue)가 true인 동안 [`Continue`](../../reference/story/#continue)는 다음 줄을 반환합니다. 줄 끝에는 줄바꿈이 있습니다.
2. 그다음 [`currentChoices`](../../reference/story/#currentchoices)에 플레이어의 선택지가 들어 있습니다. 선택지가 없으면 스토리가 끝난 것입니다.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex)로 선택지를 고르면 스토리를 계속할 수 있습니다.

## 한 번만 컴파일하기

게임에는 보통 소스 대신 컴파일된 스토리를 포함합니다. `story:ToJson()`은 컴파일된 스토리를 반환하고, [`compile` 명령](../../guides/command-line/)은 이를 파일로 저장합니다.

```luau
local story = ink.Story.new(json)
```

다음으로 [스토리를 게임에 연결](../../guides/game/)하는 방법이나 [Roblox 게임](../../roblox/games/)에서 플레이어마다 스토리를 실행하는 방법을 확인하세요.
