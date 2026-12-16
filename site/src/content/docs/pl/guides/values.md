---
title: Liczby i listy
description: Jak wartości Luau stają się wartościami ink i jak używać list ink.
sidebar:
  order: 4
---

## Liczby

ink ma liczby typu integer i float, które działają inaczej: `3 / 2` to `1` dla typu integer i `1.5` dla typu float. Luau ma jeden typ liczb, więc biblioteka je konwertuje:

- Liczba całkowita staje się liczbą typu integer.
- Każda inna liczba staje się liczbą typu float.
- `ink.float(3)` i `ink.int(3)` określają typ.
- Liczba całkowita przypisana do zmiennej z wartością typu float pozostaje typu float.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Tak jak w oficjalnym runtimie, liczby typu integer mają 32 bity i po przekroczeniu zakresu się zawijają, a liczby typu float są zaokrąglane do 32 bitów.

## Listy

Zmienna, która przechowuje `LIST` z ink, jest w Luau obiektem [`InkList`](../../reference/ink-list/).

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

Aby zmienić zmienną, przypisz nową listę:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` i `Union` zwracają nowe listy. `AddItem` i `RemoveItem` zmieniają samą listę.
