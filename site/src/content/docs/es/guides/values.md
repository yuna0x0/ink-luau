---
title: Números y listas
description: Cómo se convierten los valores de Luau en valores de ink y cómo usar las listas de ink.
sidebar:
  order: 4
---

## Números

ink tiene enteros y flotantes, y no son lo mismo: `3 / 2` es `1` con enteros y `1.5` con flotantes. Luau tiene un solo tipo de número, por lo que la biblioteca hace la conversión:

- Un número sin parte decimal se convierte en un entero.
- Cualquier otro número se convierte en un flotante.
- `ink.float(3)` e `ink.int(3)` eligen el tipo.
- Un número sin parte decimal que se asigna a una variable con un flotante sigue siendo un flotante.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Como en el runtime oficial, los enteros tienen 32 bits y dan la vuelta al desbordarse, y los flotantes se redondean a 32 bits.

## Listas

Una variable que contiene una `LIST` de ink es una [`InkList`](../../reference/ink-list/) en Luau.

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

Para cambiar la variable, asígnale una lista nueva:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` y `Union` devuelven listas nuevas. `AddItem` y `RemoveItem` cambian la propia lista.
