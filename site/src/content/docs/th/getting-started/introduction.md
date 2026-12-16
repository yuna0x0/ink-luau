---
title: บทนำ
description: ink และ ink-luau คืออะไร และโปรเจกต์ของคุณต้องใช้ส่วนใดบ้าง
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) เป็นภาษาสคริปต์ของ inkle สำหรับเรื่องที่มีตัวเลือก เรื่องหนึ่งเรื่องคือไฟล์ข้อความที่เก็บเส้นทางแยก ตัวแปร และตรรกะของเรื่องไว้ด้วย:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau เป็นพอร์ตของคอมไพเลอร์และรันไทม์ของ ink มาเป็น Luau จัดทำโดยชุมชน เกมจะขอบรรทัดถัดไปและตัวเลือกปัจจุบันจากเรื่อง แล้วเป็นผู้กำหนดว่าจะแสดงอย่างไร

## ควรใช้ส่วนใด

| สิ่งที่ต้องการทำ | ส่วนที่ใช้ |
| --- | --- |
| เล่นเรื่องในโปรแกรม Luau ใดก็ได้ | [โมดูล ink](../../guides/play/) |
| เขียนเรื่องใน Roblox Studio | [ปลั๊กอิน Studio](../../roblox/studio-plugin/) |
| ใช้บทสนทนาในเกม Roblox | [InkRoblox](../../roblox/games/) ซึ่งมีโมดูล ink อยู่แล้ว |
| เขียนเกมด้วย TypeScript | [แพ็กเกจ npm](../../roblox/roblox-ts/) |
| คอมไพล์เรื่องในบรรทัดคำสั่ง | [คำสั่งของ Lune](../../guides/command-line/) |

## ความเข้ากันได้

- พอร์ตนี้อิงตาม ink 1.2.1 และอีกหนึ่งคอมมิต ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b))
- โหลดเรื่องที่คอมไพล์ด้วย inklecate หรือ Inky ได้ ถ้ารูปแบบเป็นเวอร์ชัน 18 ถึง 21
- ข้อมูลบันทึกใช้รูปแบบของรันไทม์ทางการ เวอร์ชัน 10
- โมดูล ink ใช้เฉพาะไลบรารีมาตรฐานของ Luau และทดสอบแล้วใน Roblox Studio, Lune และ Luau แบบบรรทัดคำสั่ง

## ขั้นตอนถัดไป

- [ติดตั้ง](../installation/)ไลบรารี แล้ว[สร้างเรื่องแรก](../first-story/)
- ถ้ายังไม่เคยใช้ ink ให้อ่าน[ทำความรู้จักภาษา ink](../tour/) หรือเปิด [Playground](../../playground/)
