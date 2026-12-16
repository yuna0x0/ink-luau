---
title: เล่นเรื่อง
description: อ่านบรรทัดและตัวเลือก บันทึกความคืบหน้า และให้เกมตอบสนองอยู่เสมอ
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

ชื่อต่าง ๆ ใช้ตามรันไทม์ C# ดังนั้น [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) ของ inkle จึงใช้ได้กับที่นี่ด้วย

## ความแตกต่างจาก C#

- ดัชนีของตัวเลือกแรกคือ 1 ข้อมูลบันทึกยังใช้ตัวเลขแบบ C# จึงใช้ได้ทั้งสองฝั่ง
- อีเวนต์ เช่น `onError` เป็นฟิลด์ที่เก็บฟังก์ชันได้หนึ่งฟังก์ชัน
- ตัวเลขของ Luau ที่เป็นจำนวนเต็มจะกลายเป็นจำนวนเต็มของ ink ดู[ตัวเลขและรายการ](../values/)
- `EvaluateFunction` คืนค่าผลลัพธ์และข้อความที่พิมพ์ออกมา

## จัดการข้อผิดพลาด

กำหนด `onError` เพื่อรับข้อผิดพลาดและคำเตือนของเรื่อง ถ้าไม่กำหนด `Continue` จะแจ้งเป็นข้อผิดพลาดของ Luau

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

หลังจาก `"Error"` flow ปัจจุบันของเรื่องจะหยุด หลังจาก `"Warning"` เรื่องจะดำเนินต่อ

## เริ่มที่ knot

`ChoosePathString` ไปยัง knot หรือ stitch อาร์กิวเมนต์ที่เพิ่มต่อท้ายจะถูกส่งไปยังพารามิเตอร์ของส่วนนั้น:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## บันทึกและโหลด

`story.state` คือความคืบหน้าของผู้เล่น:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

ข้อมูลบันทึกมีตัวแปร จำนวนการเข้าชม flow และตัวเลือกปัจจุบัน แต่ไม่มีตัวเรื่อง ข้อมูลบันทึกที่ไม่ถูกต้องจะทำให้เกิดข้อผิดพลาด และสถานะจะคงอยู่เหมือนเดิม

:::caution
โหลดเฉพาะข้อมูลบันทึกที่มาจากที่จัดเก็บของคุณเอง ข้อมูลบันทึกกำหนดค่าตัวแปรใดของเรื่องก็ได้
:::

## จำกัดเวลา

เรื่องอาจมีการคำนวณที่ใช้เวลานานหรือลูปที่ไม่มีจุดสิ้นสุด เมธอด `ContinueAsync` จะหยุดหลังจากจำนวนมิลลิวินาทีที่กำหนด และทำบรรทัดเดิมต่อในการเรียกครั้งถัดไป:

```luau
-- หนึ่งครั้งต่อเฟรม
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` จะเป็นจริงจนกว่าบรรทัดนั้นจะเสร็จสมบูรณ์

## flow

flow คือตำแหน่งที่แยกจากกันในเรื่องเดียวกันและใช้ตัวแปรร่วมกัน เช่น บทสนทนาสองบทในเวลาเดียวกัน:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
