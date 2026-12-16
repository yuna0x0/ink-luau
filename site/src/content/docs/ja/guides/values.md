---
title: 数値とリスト
description: Luau の値が ink の値になる仕組みと、ink のリストの使い方を説明します。
sidebar:
  order: 4
---

## 数値

ink には整数と浮動小数点数があり、結果が異なります。`3 / 2` は、整数では `1`、浮動小数点数では `1.5` になります。Luau の数値型は 1 つなので、ライブラリが次のように変換します。

- 小数部のない数値は整数になります。
- それ以外の数値は浮動小数点数になります。
- `ink.float(3)` と `ink.int(3)` で型を指定できます。
- 浮動小数点数の変数に小数部のない数値を代入しても、浮動小数点数のままです。

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

公式ランタイムと同じように、整数は 32 ビットで、範囲を超えると折り返します。浮動小数点数は 32 ビットに丸められます。

## リスト

ink の `LIST` を持つ変数は、Luau では [`InkList`](../../reference/ink-list/) になります。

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

変数を変更するには、新しいリストを代入します。

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`、`Intersect`、`Union` は新しいリストを返します。`AddItem` と `RemoveItem` はリスト自体を変更します。
