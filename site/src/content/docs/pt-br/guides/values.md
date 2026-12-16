---
title: Números e listas
description: Como os valores do Luau se tornam valores do ink e como usar as listas do ink.
sidebar:
  order: 4
---

## Números

O ink tem inteiros e números de ponto flutuante (floats), e eles são diferentes: `3 / 2` é `1` com inteiros e `1.5` com floats. O Luau tem um único tipo de número, por isso a biblioteca faz a conversão:

- Um número sem parte decimal se torna um inteiro.
- Qualquer outro número se torna um float.
- `ink.float(3)` e `ink.int(3)` escolhem o tipo.
- Um número sem parte decimal atribuído a uma variável com um float continua sendo um float.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Como no runtime oficial, os inteiros têm 32 bits e dão a volta quando estouram, e os floats são arredondados para 32 bits.

## Listas

Uma variável que contém uma `LIST` do ink é uma [`InkList`](../../reference/ink-list/) no Luau.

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

Para alterar a variável, atribua uma nova lista:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` e `Union` retornam novas listas. `AddItem` e `RemoveItem` alteram a própria lista.
