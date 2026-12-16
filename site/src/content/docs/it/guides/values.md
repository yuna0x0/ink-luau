---
title: Numeri e liste
description: Come i valori Luau diventano valori ink, e come usare le liste ink.
sidebar:
  order: 4
---

## Numeri

ink ha numeri interi e numeri in virgola mobile (float), che si comportano in modo diverso: `3 / 2` è `1` con gli interi e `1.5` con i float. Luau ha un solo tipo di numero, quindi la libreria esegue una conversione:

- Un numero senza parte decimale diventa un intero.
- Qualsiasi altro numero diventa un float.
- `ink.float(3)` e `ink.int(3)` scelgono il tipo.
- Un numero senza parte decimale assegnato a una variabile che contiene un float resta un float.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Come nel runtime ufficiale, gli interi hanno 32 bit e in caso di overflow ripartono dall'estremo opposto, mentre i float sono arrotondati a 32 bit.

## Liste

Una variabile che contiene una `LIST` ink è una [`InkList`](../../reference/ink-list/) in Luau.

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

Per modificare la variabile, assegnale una nuova lista:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` e `Union` restituiscono nuove liste. `AddItem` e `RemoveItem` modificano la lista stessa.
