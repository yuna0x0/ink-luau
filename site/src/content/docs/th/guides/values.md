---
title: ตัวเลขและรายการ
description: ค่าของ Luau กลายเป็นค่าของ ink อย่างไร และวิธีใช้รายการของ ink
sidebar:
  order: 4
---

## ตัวเลข

ink มีจำนวนเต็มและเลขทศนิยม (float) ซึ่งให้ผลต่างกัน: `3 / 2` ได้ `1` เมื่อเป็นจำนวนเต็ม และได้ `1.5` เมื่อเป็น float ส่วน Luau มีชนิดตัวเลขเพียงชนิดเดียว ไลบรารีจึงแปลงค่าดังนี้:

- ตัวเลขที่ไม่มีเศษจะกลายเป็นจำนวนเต็ม
- ตัวเลขอื่นจะกลายเป็น float
- `ink.float(3)` และ `ink.int(3)` ใช้เลือกชนิด
- ตัวเลขที่ไม่มีเศษซึ่งกำหนดให้ตัวแปรที่เก็บ float อยู่จะยังคงเป็น float

```luau
story.variablesState.speed = ink.float(3)
story:EvaluateFunction("half", ink.float(3))
```

เช่นเดียวกับรันไทม์ทางการ จำนวนเต็มมีขนาด 32 บิตและวนกลับเมื่อเกินช่วง ส่วน float จะถูกปัดเป็น 32 บิต

## รายการ

ตัวแปรที่เก็บ `LIST` ของ ink จะเป็น [`InkList`](../../reference/ink-list/) ใน Luau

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

หากต้องการเปลี่ยนตัวแปร ให้กำหนดรายการใหม่:

```luau
local key = ink.InkList.FromString("items.key", story)
story.variablesState.items = items:Union(key)
```

`Without`, `Intersect` และ `Union` คืนค่ารายการใหม่ ส่วน `AddItem` และ `RemoveItem` เปลี่ยนตัวรายการเอง
