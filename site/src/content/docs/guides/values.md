---
title: Numbers and lists
description: How Luau values become ink values, and how to use ink lists.
sidebar:
  order: 4
---

## Numbers

ink has integers and floats, and they differ: `3 / 2` is `1` with integers and `1.5` with floats. Luau has one type of number, so the library converts:

- A whole number becomes an integer.
- Any other number becomes a float.
- `ink.float(3)` and `ink.int(3)` choose the type.
- A whole number that is assigned to a variable with a float stays a float.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

As in the official runtime, integers have 32 bits and wrap around, and floats are rounded to 32 bits.

## Lists

A variable that holds an ink `LIST` is an [`InkList`](../../reference/ink-list/) in Luau.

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

To change the variable, assign a new list:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` and `Union` return new lists. `AddItem` and `RemoveItem` change the list itself.
