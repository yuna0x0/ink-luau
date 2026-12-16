---
title: เกม Roblox
description: รันเรื่องให้ผู้เล่นทุกคนบนเซิร์ฟเวอร์และแสดงบนไคลเอนต์
sidebar:
  order: 2
---

`InkRoblox` รันเรื่องให้ผู้เล่นแต่ละคนบนเซิร์ฟเวอร์ ไคลเอนต์จะได้รับบรรทัดและตัวเลือกของเทิร์นปัจจุบัน แล้วส่งตัวเลือกที่เลือกกลับมา สร้างโมเดลด้วย `rojo build roblox.project.json -o InkRoblox.rbxm` แล้ววางไว้ใน `ReplicatedStorage`

## เซิร์ฟเวอร์

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- โปรเจกต์ที่บันทึกด้วยปลั๊กอิน Studio หรือเรื่องที่คอมไพล์แล้วในรูปแบบ JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- เริ่มที่ knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` ทำงานสำหรับผู้เล่นแต่ละคน ให้ผูกฟังก์ชันและฟังก์ชันสังเกตไว้ที่นั่น ตัวเลือกการตั้งค่าทั้งหมดอยู่ใน[เอกสารอ้างอิง API](../../reference/server/#options)

## ไคลเอนต์

```luau
local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)

local client
local view = DialogueView.new({
	parent = game:GetService("Players").LocalPlayer.PlayerGui,
	onChoose = function(index)
		client:Choose(index)
	end,
})
client = Client.new({
	onTurn = function(turn)
		view:Show(turn)
	end,
	onStop = function()
		view:Hide()
	end,
})
```

[`DialogueView`](../dialogue/) เป็นอินเทอร์เฟซตัวอย่าง หากต้องการใช้ของคุณเอง ให้แสดง `turn.lines` และ `turn.choices` ในอินเทอร์เฟซนั้น

## เทิร์น

เทิร์นคือบรรทัดทั้งหมดจนถึงตัวเลือกชุดถัดไป หรือจนสุดเนื้อหา บทสนทนาจบด้วยเทิร์นที่ไม่มีตัวเลือก ถ้าเรียก `server:Start` โดยไม่ระบุพาธ เรื่องจะดำเนินต่อจากจุดเดิม

หากต้องการเปลี่ยนแปลงเรื่องระหว่างเทิร์น ให้ใช้ `server:GetStory(player)` เช่น ใน `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## การบันทึก

ส่งดาต้าสโตร์เพื่อเก็บเรื่องของผู้เล่นแต่ละคน:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

เซิร์ฟเวอร์จะบันทึกทุกนาที เมื่อผู้เล่นออก และเมื่อเซิร์ฟเวอร์ปิด ขณะที่ผู้เล่นอยู่บนเซิร์ฟเวอร์หนึ่ง เซิร์ฟเวอร์อื่นจะโหลดข้อมูลบันทึกเดียวกันไม่ได้ เมธอด `server:Save(player)` จะบันทึกทันที

## ขีดจำกัดและการตรวจสอบ

- เรื่องที่คอมไพล์แล้วและสถานะจะอยู่บนเซิร์ฟเวอร์ ไคลเอนต์ส่งได้เฉพาะหมายเลขของเทิร์นและดัชนีของตัวเลือก เฉลี่ยไม่เกิน 5 ครั้งต่อวินาที และส่งติดกันในช่วงสั้น ๆ ได้ไม่เกิน 10 ครั้ง
- ทุกเรื่องรวมกันใช้เวลาไม่เกินประมาณ 4 มิลลิวินาทีต่อเฟรม
- เทิร์นจะหยุดหลังจากทำงานครบ 2 วินาทีหรือครบ 500 บรรทัด จากนั้นเรื่องจะกลับไปยังเทิร์นล่าสุด และ `onError` จะได้รับสาเหตุ
- ข้อความที่ผู้เล่นพิมพ์ต้องผ่านตัวกรองข้อความของ Roblox ก่อนที่เรื่องจะแสดงให้ผู้อื่นเห็น

## ตัวอย่าง

เพลสตัวอย่างมีตัวละครสองตัว ร้านค้า ไอเทมในกระเป๋าเป้ เสียงพิมพ์ และกล้องที่ตามผู้พูด:

```sh
rojo build example.project.json -o example.rbxl
```

เปิดใน Studio แล้วกด Play สคริปต์อยู่ในโฟลเดอร์ [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example)
