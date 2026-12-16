---
title: เรื่องแรก
description: คอมไพล์เรื่อง พิมพ์ทีละบรรทัด และเลือกตัวเลือก
sidebar:
  order: 3
---

โปรแกรมนี้คอมไพล์เรื่องแล้วเล่นจนจบ โดยเลือกตัวเลือกแรกเสมอ

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- แจ้งข้อผิดพลาดถ้าซอร์สไม่ถูกต้อง
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

ผลลัพธ์ที่พิมพ์ออกมา:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

ทุกเรื่องเล่นด้วยลูปนี้:

1. ตราบใดที่ [`canContinue`](../../reference/story/#cancontinue) เป็นจริง [`Continue`](../../reference/story/#continue) จะคืนค่าบรรทัดถัดไป ซึ่งลงท้ายด้วยการขึ้นบรรทัดใหม่
2. จากนั้น [`currentChoices`](../../reference/story/#currentchoices) จะมีตัวเลือกของผู้เล่น ถ้าไม่มีตัวเลือก แสดงว่าเรื่องจบแล้ว
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) เลือกตัวเลือก แล้วเรื่องจะดำเนินต่อได้

## คอมไพล์ครั้งเดียว

โดยทั่วไป เกมจะรวมเรื่องที่คอมไพล์แล้วไว้แทนซอร์ส เมธอด `story:ToJson()` คืนค่าเรื่องที่คอมไพล์แล้ว ส่วน[คำสั่ง `compile`](../../guides/command-line/) เขียนลงในไฟล์:

```luau
local story = ink.Story.new(json)
```

ต่อไป ดูวิธี[เชื่อมต่อเรื่องกับเกม](../../guides/game/) หรือวิธีรันเรื่องให้ผู้เล่นทุกคนใน[เกม Roblox](../../roblox/games/)
