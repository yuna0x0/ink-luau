---
title: คอมไพล์เรื่อง
description: คอมไพล์ซอร์ส ink จัดการข้อผิดพลาด และรวมไฟล์อื่น
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` คืนค่า [`Story`](../../reference/story/) ที่พร้อมเล่น ส่วน `ToJson` คืนค่าเรื่องที่คอมไพล์แล้วในรูปแบบของคอมไพเลอร์ทางการ รันไทม์ ink อื่นจึงโหลดได้

ตัวเลือกการตั้งค่าทั้งหมดอยู่ใน[เอกสารอ้างอิง API](../../reference/compiler/#compileroptions)

## ข้อผิดพลาดและคำเตือน

ถ้าไม่มีตัวจัดการ ข้อผิดพลาดในซอร์สจะถูกแจ้งเป็นข้อผิดพลาดของ Luau ถ้ามี `errorHandler` ข้อความจะถูกส่งไปที่นั่น และ `Compile` จะคืนค่า `nil` เมื่อเกิดข้อผิดพลาด:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

ระดับความรุนแรงคือ `"Error"`, `"Warning"` หรือ `"Author"` สำหรับบรรทัด `TODO:` คอมไพเลอร์จะหยุดที่ข้อผิดพลาดแรก

## รวมไฟล์อื่น

ไลบรารีไม่อ่านไฟล์เอง หากใช้ `INCLUDE` ให้ส่ง `fileHandler` ที่มีสองเมธอด:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- แปลงชื่อที่อยู่หลัง INCLUDE เป็นพาธหรือคีย์
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[คำสั่ง `compile`](../command-line/#compile) และ[ปลั๊กอิน Studio](../../roblox/studio-plugin/) ทำขั้นตอนนี้ให้แล้ว

## นับการเข้าชมทั้งหมด

เรื่องที่คอมไพล์แล้วจะนับการเข้าชมเฉพาะ knot และ stitch ที่เรื่องใช้จำนวนนั้น ให้กำหนด `countAllVisits = true` ถ้าเกมอ่านจำนวนด้วย [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring)
