---
title: การติดตั้ง
description: เพิ่ม ink-luau ลงในเกม Roblox หรือโปรเจกต์ Luau
sidebar:
  order: 2
---

หากต้องการเขียนและทดลองเล่นเรื่องราวใน Studio ให้[ติดตั้งตัวแก้ไข](../../roblox/studio-plugin/#install) จาก Roblox Creator Store หรือใช้ไฟล์ในเครื่อง สำหรับคอมไพเลอร์ รันไทม์ และโมดูลเกม ให้เริ่มจากสำเนาของ[ที่เก็บโค้ด](https://github.com/yuna0x0/ink-luau)

[ink.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/ink.rbxm) | [InkRoblox.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkRoblox.rbxm) | [InkStudio.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/InkStudio.rbxm) | [Ferry.rbxl](https://github.com/yuna0x0/ink-luau/releases/download/v0.1.0/Ferry.rbxl)

## คอมไพเลอร์และรันไทม์

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.1.0"
```

```sh
wally install
```

[pesde](https://pesde.dev/packages/yuna0x0/ink)

```sh
pesde add yuna0x0/ink
pesde install
```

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

[npm](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

ดู [roblox-ts](../../roblox/roblox-ts/)
