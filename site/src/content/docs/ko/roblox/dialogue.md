---
title: 대화 상자
description: DialogueView로 턴을 표시하고 사운드, 애니메이션, 카메라를 추가합니다.
sidebar:
  order: 3
---

`DialogueView`는 턴의 줄을 하나씩 표시한 다음 선택지를 표시합니다. 마우스, 터치, 키보드, 게임패드로 조작할 수 있으며 휴대폰, 태블릿, 컴퓨터, TV 화면에 맞춰집니다. 모듈을 복사해 게임에 맞게 변경하세요.

![Roblox 게임에서 선장과 나누는 대화. 선택지가 세 개 있음](~/assets/screenshots/game.webp)

![휴대폰에서 본 같은 대화](~/assets/screenshots/game-phone.webp)

## 화자

태그를 사용하면 텍스트 위에 이름이 표시됩니다.

```ink
The ferry leaves soon. # speaker: Captain
```

## 사운드, 애니메이션, 카메라

`onLine`은 줄이 나타날 때마다 그 줄과 태그를 받고, `onType`은 글자마다 호출됩니다.

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

플레이어가 줄을 한 번에 완성하면 나머지 글자에는 `onType`이 호출되지 않습니다. 동작 줄이기를 사용할 때도 텍스트가 한 번에 나타나므로 호출되지 않습니다.

## 서버 없이 사용하기

이 뷰는 `Server`와 `Client`에 의존하지 않습니다. 클라이언트에서 실행되는 스토리도 같은 형식의 턴으로 줄을 표시할 수 있습니다.

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

플레이어는 자신의 클라이언트가 하는 일을 변경할 수 있으므로, 지속적인 영향이 없는 스토리만 클라이언트에서 실행하세요.

모든 옵션과 메서드는 [API 레퍼런스](../../reference/dialogue-view/)에 있습니다.
