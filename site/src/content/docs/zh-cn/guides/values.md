---
title: 数字和列表
description: Luau 的值如何转换为 ink 的值，以及如何使用 ink 列表。
sidebar:
  order: 4
---

## 数字

ink 有整数和浮点数，而且两者不同：`3 / 2` 在整数运算中是 `1`，在浮点数运算中是 `1.5`。Luau 只有一种数字类型，因此这个库会进行转换：

- 没有小数部分的数字会成为整数。
- 其他数字会成为浮点数。
- `ink.float(3)` 和 `ink.int(3)` 可以指定类型。
- 将没有小数部分的数字赋给存放浮点数的变量时，结果仍是浮点数。

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

与官方运行时相同，整数为 32 位，溢出时会回绕，浮点数会舍入到 32 位。

## 列表

存放 ink `LIST` 的变量，在 Luau 中是 [`InkList`](../../reference/ink-list/)。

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

要更改变量，请赋予新的列表：

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`、`Intersect` 和 `Union` 返回新的列表。`AddItem` 和 `RemoveItem` 更改列表本身。
