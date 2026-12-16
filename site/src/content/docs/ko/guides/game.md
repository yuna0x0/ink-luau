---
title: 스토리를 게임에 연결하기
description: 스토리에서 게임을 호출하고, 게임에서 스토리를 읽거나 변경합니다.
sidebar:
  order: 3
---

| 목적 | 사용할 것 |
| --- | --- |
| 스토리에서 게임 호출 | [외부 함수](#external-functions) |
| 줄을 표시하는 방식 지정 | [태그](#tags) |
| 값 공유 | [변수](#variables) |
| 스토리에 값 요청 | [스토리의 함수](#functions-of-the-story) |

## 외부 함수

스토리에서 함수를 선언합니다. 이름이 같은 ink 함수는 대체 함수가 되며, 미리 보기처럼 게임이 없는 곳에서 사용됩니다.

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

첫 `Continue` 전에 Luau 함수를 바인딩하세요.

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

함수는 인수를 직접 받으며 숫자, 텍스트, 불리언, 목록을 반환할 수 있습니다. 스토리가 한 단계를 처리하는 중이므로 함수 안에서 yield하지 마세요.

### 부수 효과가 없는 함수

스토리는 다음 텍스트가 같은 줄에 속하는지 알아내기 위해 표시하는 줄보다 조금 앞서 실행됩니다. 기본적으로 외부 함수는 미리 호출되지 않습니다. 값을 반환하기만 하는 함수에는 마지막 인수로 `true`를 전달하세요. 그러면 함수가 더 일찍, 여러 번 호출될 수 있습니다.

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

게임을 변경하는 모든 함수에는 기본 설정을 사용하세요.

### 대체 함수

바인딩하지 않은 모든 함수에 ink 함수를 사용하려면 `story.allowExternalFunctionFallbacks = true`로 설정하세요. 그러지 않으면 없는 함수에 대해 첫 `Continue`에서 오류가 발생합니다.

## 태그

`currentTags`에는 현재 줄의 태그가, `choice.tags`에는 선택지의 태그가, `globalTags`에는 스토리 맨 위에 있는 태그가 들어 있습니다. 태그는 정해진 형식이 없는 텍스트입니다. 이름과 값으로 이루어진 형식이 흔히 쓰입니다.

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

태그에는 `# mood: {mood}`처럼 스토리의 값을 넣을 수 있습니다.

## 변수

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

스토리가 `VAR`나 `LIST`로 선언한 변수만 설정하거나 관찰할 수 있습니다. 관찰자는 `Continue` 이후에 마지막 값으로 한 번 호출됩니다.

## 스토리의 함수

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

이 코드는 스토리의 `=== function price(item)`을 호출합니다. 두 번째 값은 함수가 출력한 텍스트입니다.

## 보안

- 스토리는 게임이 바인딩한 함수만 호출할 수 있습니다. 런타임은 스토리나 저장 데이터에 있는 코드를 실행하지 않으며, 전역 변수를 이름으로 찾지 않습니다.
- 지속적인 영향을 주는 함수에서는 다른 입력과 마찬가지로 인수를 검사하세요.
- 멀티플레이어 게임에서는 스토리를 서버에서 실행하세요. [Roblox 게임](../../roblox/games/)을 참고하세요.
