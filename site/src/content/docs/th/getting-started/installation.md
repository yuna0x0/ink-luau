---
title: การติดตั้ง
description: เพิ่ม ink-luau ลงในเกม Roblox หรือโปรเจกต์ Luau
sidebar:
  order: 2
---

โปรเจกต์นี้ยังไม่มีรุ่นที่เผยแพร่ จึงต้องติดตั้งจากสำเนาของ[ที่เก็บโค้ด](https://github.com/yuna0x0/ink-luau)

## Luau, Lune และอื่น ๆ

คัดลอกโฟลเดอร์ `src` ไปไว้ในโปรเจกต์และตั้งชื่อว่า `ink`:

```luau
local ink = require("./ink")
```

## Roblox

โมเดลสร้างด้วย [Rojo](https://rojo.space) ซึ่ง [Rokit](https://github.com/rojo-rbx/rokit) จะติดตั้งให้พร้อมกับเครื่องมืออื่นของที่เก็บโค้ด:

```sh
rokit install
```

| โมเดล | คำสั่ง | ตำแหน่งที่วาง |
| --- | --- | --- |
| โมดูล ink | `rojo build default.project.json -o ink.rbxm` | `ReplicatedStorage` |
| InkRoblox พร้อมโมดูล ink | `rojo build roblox.project.json -o InkRoblox.rbxm` | `ReplicatedStorage` |
| ปลั๊กอิน Studio | `rojo build plugin.project.json -o InkStudio.rbxm` | โฟลเดอร์ Plugins ในเครื่องของ Studio |

```luau
local ink = require(game:GetService("ReplicatedStorage").ink)
```

ในโปรเจกต์ Rojo คุณยังกำหนด `$path` ให้ชี้ไปที่โฟลเดอร์ `src` ได้ด้วย

## roblox-ts

ดู [roblox-ts](../../roblox/roblox-ts/)
