---
title: การแปลภาษา
description: แปลบรรทัดและตัวเลือกด้วยตารางแปลภาษาของ Roblox
sidebar:
  order: 4
---

## กำกับข้อความ

กำหนดคีย์ให้บรรทัดหรือตัวเลือกด้วยแท็ก `loc` และส่งตัวแปรด้วย `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## รวบรวมข้อความ

[คอมไพล์เรื่อง](../../guides/command-line/) แล้วเขียนตาราง:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

ในตาราง ตัวแปรจะเป็น `{name}` และคำแปลวางไว้ที่ตำแหน่งอื่นของประโยคได้ เพิ่มคอลัมน์สำหรับแต่ละภาษา แล้วนำเข้าไฟล์เป็น `LocalizationTable` ใน Studio รันคำสั่งอีกครั้งหลังจากแก้ไขเรื่อง คำแปลจะยังคงอยู่

## แสดงคำแปล

บนไคลเอนต์ ให้ส่ง `translate` ไปยัง[กล่องบทสนทนา](../dialogue/):

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` ใช้ภาษาของผู้เล่นในเครื่องและรอจนกว่าตารางจะโหลดเสร็จ ข้อความที่ไม่มีคีย์หรือไม่มีคำแปลจะแสดงตามที่อยู่ในเรื่อง
