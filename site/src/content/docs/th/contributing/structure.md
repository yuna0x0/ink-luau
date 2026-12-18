---
title: โครงสร้าง
description: สิ่งต่าง ๆ อยู่ที่ใดในที่เก็บโค้ด
sidebar:
  order: 2
---

| โฟลเดอร์ | เนื้อหา |
| --- | --- |
| `modules/ink/src` | รันไทม์ และคอมไพเลอร์ใน `modules/ink/src/compiler` |
| `modules/roblox/src` | เลเยอร์ Roblox โดย `modules/roblox/src/core` ไม่ใช้ API ของ Roblox |
| `modules/debugger` | ตรวจสอบตัวแปรใน Studio |
| `modules/cli` | คอมไพล์เรื่องและส่งออกคำแปล |
| `starter` | เทมเพลต NPC และบทสนทนา |
| `plugin` | ปลั๊กอิน Studio โดย `plugin/core` ไม่ใช้ API ของ Studio |
| `example` | เพลสตัวอย่าง |
| `place` | การตั้งค่าที่เพลสทั้งหมดใช้ร่วมกัน |
| `tests` | การทดสอบ พร้อมเรื่องและผลลัพธ์ที่คาดไว้ |
| `tools` | คำสั่งของ Lune โปรแกรมอ้างอิงใน C# และสคริปต์อื่น |
| `site` | เว็บไซต์นี้ |
| `agent` | การตัดสินใจ การค้นคว้า และความคืบหน้าของโปรเจกต์ |

## รันไทม์และคอมไพเลอร์

`modules/ink/src/init.luau` ส่งออก API สาธารณะ

| โมดูล | หน้าที่ |
| --- | --- |
| `Story` | รันเนื้อหาและให้เมธอดสาธารณะ |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | ความคืบหน้าของผู้เล่น |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | เรื่องที่คอมไพล์แล้วและ JSON ของเรื่อง |
| `NativeFunctions`, `Numbers`, `SeededRandom` | ตัวดำเนินการ ชนิดตัวเลข และตัวเลขสุ่มแบบเดียวกับ .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | รายการ |
| `HostValues` | แปลงระหว่างค่าของ Luau กับค่าของ ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | อ่านซอร์ส ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | เขียนออบเจกต์ของรันไทม์ |

## การตัดสินใจ

`agent/decisions` มีบันทึกที่มีหมายเลขกำกับสำหรับการตัดสินใจสำคัญแต่ละเรื่อง เช่น API ชนิดตัวเลข ตัวแก้ไข และเลเยอร์ Roblox เมื่อการตัดสินใจเปลี่ยน จะเพิ่มบันทึกใหม่
