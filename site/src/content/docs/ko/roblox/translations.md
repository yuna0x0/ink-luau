---
title: 번역
description: Roblox 현지화 테이블로 줄과 선택지를 번역합니다.
sidebar:
  order: 4
---

## 번역할 텍스트 지정하기

`loc` 태그로 줄이나 선택지에 키를 지정하고, `arg`로 변수를 전달하세요.

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## 텍스트 모으기

[스토리를 컴파일](../../guides/command-line/)한 다음 테이블을 만드세요.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

변수는 테이블에서 `{name}` 형태로 나타나며, 번역에서는 문장의 다른 위치에 넣을 수 있습니다. 언어마다 열을 추가하고 Studio에서 파일을 `LocalizationTable`로 가져오세요. 스토리를 변경한 뒤에는 명령을 다시 실행하세요. 번역은 유지됩니다.

## 번역 표시하기

클라이언트에서 [대화 상자](../dialogue/)에 `translate`를 전달하세요.

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator`는 로컬 플레이어의 언어를 사용하며 테이블을 불러올 때까지 기다립니다. 키나 번역이 없는 텍스트는 스토리에 있는 그대로 표시됩니다.
