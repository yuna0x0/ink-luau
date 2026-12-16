---
title: roblox-ts
description: ใช้โมดูล ink ในเกม roblox-ts
sidebar:
  order: 5
---

แพ็กเกจ npm `@yuna0x0/ink-luau` มีคอมไพเลอร์ รันไทม์ และการประกาศชนิดของ TypeScript แต่ไม่มีเลเยอร์ Roblox

## ติดตั้ง

แพ็กเกจนี้ยังไม่เผยแพร่ ให้รัน `pnpm pack --out ink.tgz` ในสำเนาของที่เก็บโค้ด แล้วรัน `pnpm add /path/to/ink.tgz` ในเกมของคุณ

เพิ่ม scope ใน `compilerOptions` ของ `tsconfig.json`:

```json
"typeRoots": ["node_modules/@rbxts", "node_modules/@yuna0x0"]
```

แมปทั้งสอง scope ในไฟล์โปรเจกต์ Rojo ภายใต้ `ReplicatedStorage.rbxts_include`:

```json
"node_modules": {
	"$className": "Folder",
	"@rbxts": { "$path": "node_modules/@rbxts" },
	"@yuna0x0": { "$path": "node_modules/@yuna0x0" }
}
```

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
