---
title: การตั้งค่าและการทดสอบ
description: ติดตั้งเครื่องมือ รันการทดสอบ และตรวจสอบการเปลี่ยนแปลง
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) ติดตั้งเครื่องมือตามเวอร์ชันใน `rokit.toml`

## รันการทดสอบ

การทดสอบชุดเดียวกันรันได้ในสามสภาพแวดล้อม:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

เปิด `test.rbxl` ใน Roblox Studio กด Run แล้วอ่านหน้าต่าง Output

| การทดสอบ | วิธีรัน |
| --- | --- |
| เซิร์ฟเวอร์ ไคลเอนต์ และการบันทึก | สร้าง `tests/multiplayer` เป็นเพลส และสร้าง `tests/multiplayer/plugin.project.json` เป็นปลั๊กอินในเครื่อง แล้วเปิดเพลสใน Studio |
| roblox-ts | รัน `pnpm install --frozen-lockfile` และ `pnpm test:roblox-ts` แล้วรัน `build/ink-roblox-ts.rbxl` ใน Studio |
| ความครอบคลุมของการทดสอบ | `lune run tools/lune/coverage` |

## ตรวจสอบการเปลี่ยนแปลง

```sh
stylua --check src tests tools/lune plugin roblox example site/src
selene src tests tools/lune plugin/core roblox/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" src tests plugin/core roblox/core
```

CI รันการตรวจสอบเหล่านี้ รันการทดสอบใน Lune และ Luau และสร้างโมเดลกับเพลสทั้งหมด CI ไม่ได้รัน Roblox Studio ดังนั้นให้ระบุใน pull request ว่าคุณตรวจสอบอะไรใน Studio แล้วบ้าง

## ข้อตกลง

- `src` ใช้เฉพาะไลบรารีมาตรฐานของ Luau
- พฤติกรรมเป็นไปตามคอมไพเลอร์และรันไทม์ทางการ ถ้าต่างจากเอกสารของ inkle ให้ยึดตามโปรแกรม
- ถ้าคุณเปลี่ยน API สาธารณะ ให้แก้ไข `index.d.ts` ด้วย สมาชิกสาธารณะทุกตัวต้องมีคอมเมนต์ เพราะเอกสารอ้างอิง API สร้างจากคอมเมนต์เหล่านี้
- อ่าน `agent/rules/sources.md` ก่อนคัดลอกหรือพอร์ตโค้ดจากโปรเจกต์อื่น
