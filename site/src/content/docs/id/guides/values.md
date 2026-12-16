---
title: Angka dan daftar
description: Cara nilai Luau menjadi nilai ink, dan cara menggunakan daftar ink.
sidebar:
  order: 4
---

## Angka

ink memiliki integer dan float, dan keduanya berbeda: `3 / 2` adalah `1` dengan integer dan `1.5` dengan float. Luau memiliki satu tipe angka, jadi pustaka ini mengonversinya:

- Bilangan bulat menjadi integer.
- Angka lainnya menjadi float.
- `ink.float(3)` dan `ink.int(3)` menentukan tipenya.
- Bilangan bulat yang diberikan ke variabel yang berisi float tetap menjadi float.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Seperti pada runtime resmi, integer berukuran 32 bit dan kembali ke ujung lain rentangnya saat melampaui batas, sedangkan float dibulatkan ke 32 bit.

## Daftar

Variabel yang berisi `LIST` ink adalah sebuah [`InkList`](../../reference/ink-list/) di Luau.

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

Untuk mengubah variabelnya, berikan daftar baru:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect`, dan `Union` mengembalikan daftar baru. `AddItem` dan `RemoveItem` mengubah daftar itu sendiri.
