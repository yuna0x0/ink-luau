---
title: Sayılar ve listeler
description: Luau değerlerinin ink değerlerine nasıl dönüştüğü ve ink listelerinin nasıl kullanıldığı.
sidebar:
  order: 4
---

## Sayılar

ink'te tam sayılar ve ondalıklı sayılar (float) vardır ve bunlar farklı davranır: `3 / 2`, tam sayılarla `1`, float ile `1.5` eder. Luau'da tek bir sayı türü olduğundan kütüphane dönüştürme yapar:

- Tam değerli bir sayı, tam sayı olur.
- Diğer tüm sayılar float olur.
- `ink.float(3)` ve `ink.int(3)` türü seçer.
- Float içeren bir değişkene atanan tam değerli sayı float olarak kalır.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Resmî çalışma zamanında olduğu gibi tam sayılar 32 bittir ve taşma durumunda başa sarar, float değerler ise 32 bite yuvarlanır.

## Listeler

ink `LIST` değeri tutan bir değişken, Luau'da [`InkList`](../../reference/ink-list/) olur.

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

Değişkeni değiştirmek için yeni bir liste atayın:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` ve `Union` yeni listeler döndürür. `AddItem` ve `RemoveItem` ise listenin kendisini değiştirir.
