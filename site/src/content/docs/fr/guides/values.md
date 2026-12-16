---
title: Nombres et listes
description: Comment les valeurs Luau deviennent des valeurs ink, et comment utiliser les listes ink.
sidebar:
  order: 4
---

## Nombres

ink a des entiers et des flottants, qui se comportent différemment : `3 / 2` vaut `1` avec des entiers et `1.5` avec des flottants. Luau n’a qu’un seul type de nombre. La bibliothèque effectue donc une conversion :

- Un nombre entier devient un entier.
- Tout autre nombre devient un flottant.
- `ink.float(3)` et `ink.int(3)` choisissent le type.
- Un nombre entier affecté à une variable qui contient un flottant reste un flottant.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Comme dans le runtime officiel, les entiers ont 32 bits et repartent de l’autre extrémité en cas de dépassement, et les flottants sont arrondis à 32 bits.

## Listes

Une variable qui contient une `LIST` ink est une [`InkList`](../../reference/ink-list/) en Luau.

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

Pour modifier la variable, affectez-lui une nouvelle liste :

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` et `Union` renvoient de nouvelles listes. `AddItem` et `RemoveItem` modifient la liste elle-même.
