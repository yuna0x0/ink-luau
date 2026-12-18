---
title: roblox-ts
description: ใช้ ink, InkRoblox และ InkDebugger ใน TypeScript
sidebar:
  order: 5
---

[เฉพาะคอมไพเลอร์และรันไทม์](https://www.npmjs.com/package/@yuna0x0/ink-luau)

```sh
npm install @yuna0x0/ink-luau
```

## ติดตั้ง

**บทสนทนาแบบผู้เล่นหลายคน**

```sh
npm install @yuna0x0/ink-luau @yuna0x0/ink-roblox
```

เพิ่ม scope ใน `compilerOptions` ของ `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

กำหนดตำแหน่งของแต่ละแพ็กเกจแยกกันใน Rojo อย่าแชร์ทั้งขอบเขตหากมี InkDebugger อยู่ด้วย

หากใช้เฉพาะ ink ให้ข้ามรายการ `ink-roblox` ใน Rojo

[default.project.json](https://github.com/yuna0x0/ink-luau/blob/main/tests/roblox-ts/default.project.json)

**ReplicatedStorage > rbxts_include**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": { "$path": "node_modules/@rbxts" },
  "@yuna0x0": {
    "$className": "Folder",
    "ink-luau": { "$path": "node_modules/@yuna0x0/ink-luau" },
    "ink-roblox": { "$path": "node_modules/@yuna0x0/ink-roblox" }
  }
}
```

```ts
import { Server } from "@yuna0x0/ink-roblox";

const server = new Server({ story: json });
```

<details>
<summary>ตัวดีบักใน Studio (ไม่บังคับ)</summary>

วาง InkDebugger ไว้ใต้ ServerScriptService ใช้เฉพาะข้อมูลทดสอบ

```sh
npm install @yuna0x0/ink-roblox-debugger
```

**ServerScriptService**

```json
"node_modules": {
  "$className": "Folder",
  "@yuna0x0": {
    "$className": "Folder",
    "ink-roblox-debugger": { "$path": "node_modules/@yuna0x0/ink-roblox-debugger" }
  }
}
```

```ts
import { attach } from "@yuna0x0/ink-roblox-debugger";

if (game.GetService("RunService").IsStudio()) {
    attach(server, "View");
}
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## การใช้งาน

```ts
import ink from "@yuna0x0/ink-luau";

const story = new ink.Story(json);
while (story.canContinue) {
	print(story.Continue(), story.currentTags);
}

const first = story.currentChoices[0];
if (first !== undefined) {
	story.ChooseChoiceIndex(first.index);
}
```

- อาร์เรย์ใน TypeScript เริ่มที่ 0 แต่ `index` ของตัวเลือกแรกคือ 1 ส่ง `choice.index` ให้ `ChooseChoiceIndex` โดยไม่ต้องแก้ไข
- `new ink.Compiler(source).Compile()` คอมไพล์ซอร์ส ink ถ้าคุณส่ง `errorHandler` ให้ตรวจสอบว่าผลลัพธ์ไม่ใช่ `undefined`
- `const [result, text] = story.EvaluateFunction("add", 1, 2)` อ่านค่าที่คืนมาทั้งสองค่า

ดู[การประกาศชนิด](../../reference/roblox-ts/)
