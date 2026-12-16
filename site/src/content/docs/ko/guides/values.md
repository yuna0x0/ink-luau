---
title: 숫자와 목록
description: Luau 값이 ink 값으로 변환되는 방식과 ink 목록을 사용하는 방법을 설명합니다.
sidebar:
  order: 4
---

## 숫자

ink에는 정수와 부동 소수점 수가 있으며 결과가 서로 다릅니다. `3 / 2`는 정수에서는 `1`이고 부동 소수점 수에서는 `1.5`입니다. Luau에는 숫자 타입이 하나뿐이므로 라이브러리가 다음과 같이 변환합니다.

- 소수부가 없는 숫자는 정수가 됩니다.
- 그 밖의 숫자는 부동 소수점 수가 됩니다.
- `ink.float(3)`과 `ink.int(3)`으로 타입을 지정합니다.
- 부동 소수점 수가 들어 있는 변수에 소수부가 없는 숫자를 대입해도 부동 소수점 수로 유지됩니다.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

공식 런타임과 마찬가지로 정수는 32비트이며 범위를 넘으면 순환합니다. 부동 소수점 수는 32비트로 반올림됩니다.

## 목록

ink `LIST`가 들어 있는 변수는 Luau에서 [`InkList`](../../reference/ink-list/)입니다.

```ink
LIST items = key, (lamp), rope
```

```luau
local items = story.variablesState.items

print(items) -- lamp
print(#items) -- 1
print(items:ContainsItemNamed("key")) -- false
for _, item in items do
	print(item.itemName, item.value)
end
```

변수를 변경하려면 새 목록을 대입하세요.

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect`, `Union`은 새 목록을 반환합니다. `AddItem`과 `RemoveItem`은 목록 자체를 변경합니다.
