---
title: roblox-ts
description: ใช้ ink, InkRoblox และ InkDebugger ใน TypeScript
sidebar:
  order: 5
---

[เฉพาะคอมไพเลอร์และรันไทม์](https://www.npmjs.com/package/@rbxts/ink)

```sh
npm install @rbxts/ink
```

## ติดตั้ง

**บทสนทนาแบบผู้เล่นหลายคน**

```sh
npm install @rbxts/ink @rbxts/ink-roblox
```

ตรวจสอบ `compilerOptions` ใน `tsconfig.json` และเก็บเส้นทางของชนิดข้อมูลอื่นที่โปรเจกต์ต้องใช้ไว้

```json
"typeRoots": ["node_modules/@rbxts"]
```

กำหนดตำแหน่งของแต่ละแพ็กเกจแยกกันใน Rojo อย่าแชร์ทั้งขอบเขตหากมี InkDebugger อยู่ด้วย

หากใช้เฉพาะ ink ให้ข้ามรายการ `ink-roblox` ใน Rojo

[default.project.json](https://github.com/yuna0x0/ink-luau/blob/main/tests/roblox-ts/default.project.json)

**ReplicatedStorage > rbxts_include**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": {
    "$className": "Folder",
    "ink": { "$path": "node_modules/@rbxts/ink" },
    "ink-roblox": { "$path": "node_modules/@rbxts/ink-roblox" }
  }
}
```

```ts
import { Server } from "@rbxts/ink-roblox";

const server = new Server({ story: json });
```

<details>
<summary>ตัวดีบักใน Studio (ไม่บังคับ)</summary>

วาง InkDebugger ไว้ใต้ ServerScriptService ใช้เฉพาะข้อมูลทดสอบ

```sh
npm install @rbxts/ink-debugger
```

**ServerScriptService**

```json
"node_modules": {
  "$className": "Folder",
  "@rbxts": {
    "$className": "Folder",
    "ink-debugger": { "$path": "node_modules/@rbxts/ink-debugger" }
  }
}
```

```ts
import { attach } from "@rbxts/ink-debugger";

if (game.GetService("RunService").IsStudio()) {
    attach(server, "View");
}
```

[InkDebugger API](../../reference/ink-debugger/)

</details>

## การย้ายแพ็กเกจ

| แพ็กเกจเดิม (≤ 0.2.1) | แพ็กเกจใหม่ (≥ 0.2.2) |
| --- | --- |
| `@yuna0x0/ink-luau` | `@rbxts/ink` |
| `@yuna0x0/ink-roblox` | `@rbxts/ink-roblox` |
| `@yuna0x0/ink-roblox-debugger` | `@rbxts/ink-debugger` |

1. ใน `package.json` ให้เปลี่ยนเฉพาะแพ็กเกจ ink ที่ใช้อยู่ เลือกเวอร์ชันเดียวกันทุกแพ็กเกจแล้วเรียกใช้ `npm install` เพื่ออัปเดตไฟล์ล็อก
2. อัปเดตคำสั่งนำเข้าใน TypeScript และเส้นทางใน Rojo พร้อมกัน หากแชร์ทั้งโฟลเดอร์ `@rbxts` ให้เปลี่ยนเป็นกำหนดเส้นทางแยกสำหรับแต่ละแพ็กเกจที่แชร์ รวมถึงไลบรารีอื่นที่เกมใช้ เก็บ InkDebugger ไว้บนเซิร์ฟเวอร์เท่านั้น
3. ลบ `node_modules/@yuna0x0` ออกจาก `typeRoots` เมื่อไม่มีแพ็กเกจอื่นต้องใช้เส้นทางนี้แล้วเท่านั้น จากนั้นบิลด์ใหม่ด้วย `npx rbxtsc`

## การใช้งาน

```ts
import ink from "@rbxts/ink";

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
