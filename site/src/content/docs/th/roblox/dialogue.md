---
title: กล่องบทสนทนา
description: แสดงเทิร์นด้วย DialogueView และเพิ่มเสียง แอนิเมชัน และกล้อง
sidebar:
  order: 3
---

`DialogueView` แสดงบรรทัดของเทิร์นทีละบรรทัด แล้วจึงแสดงตัวเลือก ใช้ได้กับเมาส์ การสัมผัส คีย์บอร์ด และเกมแพด และปรับให้พอดีกับโทรศัพท์ แท็บเล็ต คอมพิวเตอร์ และทีวี คัดลอกโมดูลนี้แล้วแก้ไขให้เหมาะกับเกมของคุณ

![บทสนทนากับกัปตันในเกม Roblox พร้อมตัวเลือกสามข้อ](~/assets/screenshots/game.webp)

![บทสนทนาเดียวกันบนโทรศัพท์](~/assets/screenshots/game-phone.webp)

## ผู้พูด

แท็กใช้แสดงชื่อเหนือข้อความ:

```ink
The ferry leaves soon. # speaker: Captain
```

## เสียง แอนิเมชัน และกล้อง

`onLine` ได้รับทุกบรรทัดพร้อมแท็กเมื่อบรรทัดนั้นปรากฏ ส่วน `onType` ได้รับทุกอักขระ:

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

`onType` จะไม่ถูกเรียกสำหรับส่วนที่เหลือของบรรทัดที่ผู้เล่นกดให้แสดงจนครบ หรือเมื่อเปิดการลดการเคลื่อนไหว ซึ่งข้อความจะปรากฏทั้งหมดในทันที

## ใช้งานโดยไม่มีเซิร์ฟเวอร์

ส่วนแสดงผลนี้ไม่ขึ้นกับ `Server` และ `Client` เรื่องที่รันบนไคลเอนต์แสดงบรรทัดได้โดยใช้เทิร์นรูปแบบเดียวกัน:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

รันเรื่องบนไคลเอนต์เฉพาะเมื่อเรื่องนั้นไม่มีผลถาวร เพราะผู้เล่นเปลี่ยนการทำงานของไคลเอนต์ของตนได้

ตัวเลือกการตั้งค่าและเมธอดทั้งหมดอยู่ใน[เอกสารอ้างอิง API](../../reference/dialogue-view/)
