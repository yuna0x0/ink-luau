---
title: Zahlen und Listen
description: Wie aus Luau-Werten ink-Werte werden und wie du Listen von ink verwendest.
sidebar:
  order: 4
---

## Zahlen

ink kennt Integer und Floats, und sie verhalten sich unterschiedlich: `3 / 2` ist mit Integern `1` und mit Floats `1.5`. Luau hat nur einen Zahlentyp, deshalb wandelt die Bibliothek um:

- Eine ganze Zahl wird zu einem Integer.
- Jede andere Zahl wird zu einem Float.
- `ink.float(3)` und `ink.int(3)` legen den Typ fest.
- Eine ganze Zahl, die einer Variable mit einem Float zugewiesen wird, bleibt ein Float.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Wie in der offiziellen Runtime haben Integer 32 Bit und laufen bei einem Überlauf um. Floats werden auf 32 Bit gerundet.

## Listen

Eine Variable, die eine ink-`LIST` enthält, ist in Luau eine [`InkList`](../../reference/ink-list/).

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

Weise eine neue Liste zu, um die Variable zu ändern:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` und `Union` geben neue Listen zurück. `AddItem` und `RemoveItem` ändern die Liste selbst.
