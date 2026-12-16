---
title: บรรทัดคำสั่ง
description: คอมไพล์เรื่องและรวบรวมข้อความสำหรับการแปลด้วย Lune
sidebar:
  order: 5
---

ที่เก็บโค้ดมีสองคำสั่งสำหรับ [Lune](https://lune-org.github.io/docs) ให้รันในโฟลเดอร์ของที่เก็บโค้ดหลังจาก `rokit install`

## compile

คอมไพล์ไฟล์ ink เป็น JSON

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| ตัวเลือก | ความหมาย |
| --- | --- |
| `-o PATH` | ไฟล์ผลลัพธ์ ค่าเริ่มต้นคือชื่อไฟล์นำเข้าที่เติม `.json` ต่อท้าย |
| `-c`, `--count-all-visits` | นับการเข้าชม knot, stitch, ตัวเลือก และ gather ทั้งหมด |

`INCLUDE` อ้างอิงจากโฟลเดอร์ของไฟล์หลัก และออกนอกโฟลเดอร์นั้นไม่ได้

## strings

รวบรวมข้อความของเรื่องที่คอมไพล์แล้วลงในตารางสำหรับระบบแปลภาษาของ Roblox

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

รันอีกครั้งหลังจากแก้ไขเรื่อง คำแปลที่อยู่ในไฟล์จะยังคงอยู่ ดู[การแปลภาษา](../../roblox/translations/)
