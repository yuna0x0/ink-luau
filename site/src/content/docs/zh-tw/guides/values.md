---
title: 數字與清單
description: Luau 的值如何轉換成 ink 的值，以及如何使用 ink 清單。
sidebar:
  order: 4
---

## 數字

ink 有整數與浮點數，而且兩者不同：`3 / 2` 在整數運算中是 `1`，在浮點數運算中是 `1.5`。Luau 只有一種數字型別，因此程式庫會進行轉換：

- 沒有小數部分的數字會成為整數。
- 其他數字會成為浮點數。
- `ink.float(3)` 與 `ink.int(3)` 可以指定型別。
- 將沒有小數部分的數字指派給存放浮點數的變數時，結果仍是浮點數。

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

與官方執行階段相同，整數為 32 位元，溢位時會繞回；浮點數會捨入到 32 位元。

## 清單

存放 ink `LIST` 的變數，在 Luau 中是 [`InkList`](../../reference/ink-list/)。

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

若要變更變數，請指派新的清單：

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`、`Intersect` 與 `Union` 會傳回新的清單。`AddItem` 與 `RemoveItem` 會變更清單本身。
