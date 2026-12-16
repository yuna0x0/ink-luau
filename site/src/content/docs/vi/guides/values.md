---
title: Số và danh sách
description: Cách giá trị Luau trở thành giá trị ink, và cách dùng danh sách ink.
sidebar:
  order: 4
---

## Số

ink có số nguyên (integer) và số thực (float), và chúng khác nhau: `3 / 2` là `1` với integer và `1.5` với float. Luau chỉ có một kiểu số, vì vậy thư viện sẽ chuyển đổi:

- Số nguyên trở thành integer.
- Mọi số khác trở thành float.
- `ink.float(3)` và `ink.int(3)` chỉ định kiểu.
- Số nguyên được gán cho một biến đang chứa float vẫn là float.

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

Giống như trong runtime chính thức, integer có 32 bit và quay vòng khi tràn số, còn float được làm tròn về 32 bit.

## Danh sách

Biến chứa một `LIST` của ink là một [`InkList`](../../reference/ink-list/) trong Luau.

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

Để thay đổi biến, hãy gán một danh sách mới:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` và `Union` trả về danh sách mới. `AddItem` và `RemoveItem` thay đổi chính danh sách đó.
