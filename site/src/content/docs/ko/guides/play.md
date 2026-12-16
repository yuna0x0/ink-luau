---
title: 스토리 플레이하기
description: 줄과 선택지를 읽고, 진행 상황을 저장하고, 게임의 반응성을 유지합니다.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

이름은 C# 런타임과 같으므로 inkle의 [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md)도 그대로 적용됩니다.

## C#과의 차이점

- 첫 번째 선택지의 인덱스는 1입니다. 저장 데이터는 C#의 번호를 유지하므로 양쪽에서 모두 사용할 수 있습니다.
- `onError` 같은 이벤트는 함수 하나를 담는 필드입니다.
- Luau의 정수 값은 ink의 정수가 됩니다. [숫자와 목록](../values/)을 참고하세요.
- `EvaluateFunction`은 결과와 출력된 텍스트를 반환합니다.

## 오류 처리하기

스토리의 오류와 경고를 받으려면 `onError`를 설정하세요. 설정하지 않으면 `Continue`가 Luau 오류를 발생시킵니다.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

`"Error"` 이후에는 스토리의 현재 flow가 멈춥니다. `"Warning"` 이후에는 계속 진행됩니다.

## knot에서 시작하기

`ChoosePathString`은 knot이나 stitch로 이동합니다. 추가 인수는 해당 knot이나 stitch의 매개변수로 전달됩니다.

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## 저장과 불러오기

`story.state`는 플레이어의 진행 상황입니다.

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

저장 데이터에는 변수, 방문 횟수, flow, 현재 선택지가 들어 있지만 스토리 자체는 들어 있지 않습니다. 잘못된 저장 데이터를 불러오면 오류가 발생하고 상태는 그대로 유지됩니다.

:::caution
직접 관리하는 저장 공간에서 가져온 저장 데이터만 불러오세요. 저장 데이터는 스토리의 모든 변수를 설정할 수 있습니다.
:::

## 시간 제한하기

스토리에는 오래 걸리는 계산이나 끝나지 않는 루프가 있을 수 있습니다. `ContinueAsync`는 지정한 밀리초가 지나면 멈추고, 다음 호출에서 같은 줄을 이어서 처리합니다.

```luau
-- 프레임마다 한 번
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

줄이 완성될 때까지 `canContinue`는 true로 유지됩니다.

## flow

flow는 같은 스토리 안에 있는 별도의 위치이며 변수를 공유합니다. 예를 들어 두 대화를 동시에 진행할 수 있습니다.

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
