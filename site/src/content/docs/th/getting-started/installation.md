---
title: การติดตั้ง
description: เพิ่ม ink-luau ลงในเกม Roblox หรือโปรเจกต์ Luau
sidebar:
  order: 2
---

[ลองคุยกับ NPC ตัวแรก](../../roblox/studio-plugin/#talk-to-your-first-npc)

หากต้องการเขียนและทดลองเล่นเรื่องราวใน Studio ให้[ติดตั้งตัวแก้ไข](../../roblox/studio-plugin/#install) จาก Roblox Creator Store หรือใช้ไฟล์ในเครื่อง

- [โมดูล ink (ink.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/ink.rbxm)
- [InkRoblox พร้อมโมดูล ink (InkRoblox.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkRoblox.rbxm)
- [ปลั๊กอิน Studio (InkStudio.rbxm)](https://github.com/yuna0x0/ink-luau/releases/download/inkstudio-v0.5.3/InkStudio.rbxm)
- [The Last Ferry (Ferry.rbxl)](https://github.com/yuna0x0/ink-luau/raw/main/example/Ferry.rbxl)

## บทสนทนาแบบผู้เล่นหลายคน

เลือกตัวจัดการแพ็กเกจหนึ่งตัว InkRoblox จะติดตั้ง ink ให้ด้วย เปลี่ยนเวอร์ชันในไฟล์โปรเจกต์ InkStudio จะไม่แก้ไขแพ็กเกจเหล่านี้

<details>
<summary>Wally</summary>

```toml
[dependencies]
InkRoblox = "yuna0x0/ink-roblox@0.2.2"
```

```sh
wally install
```

`Packages` → `ReplicatedStorage.Packages`

</details>

<details>
<summary>pesde</summary>

[Rojo](https://docs.pesde.dev/guides/roblox/) → `pesde init` → `roblox` → `pesde/scripts_rojo`

```sh
pesde add yuna0x0/ink_roblox --alias InkRoblox
pesde install
```

`roblox_packages` → `ReplicatedStorage.Packages`

</details>

[npm (roblox-ts)](../../roblox/roblox-ts/)

ใช้คำสั่งนำเข้าเหล่านี้ในสคริปต์ของคุณ เทมเพลตเริ่มต้นใช้โมเดล Studio

```luau
local packages = game:GetService("ReplicatedStorage"):WaitForChild("Packages")
local InkRoblox = require(packages:WaitForChild("InkRoblox"))
local Server, Stories, Interaction = InkRoblox.Server, InkRoblox.Stories, InkRoblox.Interaction
local Client, DialogueView = InkRoblox.Client, InkRoblox.DialogueView
```

[InkRoblox API](../../reference/server/)

<details>
<summary>ตัวดีบักใน Studio (ไม่บังคับ)</summary>

วาง InkDebugger ไว้ใต้ ServerScriptService ใช้เฉพาะข้อมูลทดสอบ

**Studio**

[InkDebugger.rbxm](https://github.com/yuna0x0/ink-luau/releases/download/v0.2.2/InkDebugger.rbxm) → `ServerScriptService`

**Wally**

```toml
[server-dependencies]
InkDebugger = "yuna0x0/ink-debugger@0.2.2"
```

```sh
wally install
```

`ServerPackages` → `ServerScriptService.ServerPackages`

**pesde**

```sh
pesde add yuna0x0/ink_debugger --target roblox_server --alias InkDebugger
pesde install
```

`roblox_server_packages` → `ServerScriptService.ServerPackages`

```luau
if game:GetService("RunService"):IsStudio() then
    local scripts = game:GetService("ServerScriptService")
    local InkDebugger = require(scripts.ServerPackages.InkDebugger)
    InkDebugger.attach(server, "View")
end
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## คอมไพเลอร์และรันไทม์

[Wally](https://wally.run/package/yuna0x0/ink)

```toml
[dependencies]
ink = "yuna0x0/ink@0.2.2"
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

คัดลอกโฟลเดอร์ `modules/ink/src` ไปไว้ในโปรเจกต์และตั้งชื่อว่า `ink`:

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

ในโปรเจกต์ Rojo คุณยังกำหนด `$path` ให้ชี้ไปที่โฟลเดอร์ `modules/ink/src` ได้ด้วย

## roblox-ts

[npm](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

ดู [roblox-ts](../../roblox/roblox-ts/)
