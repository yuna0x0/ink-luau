---
title: Penyiapan dan pengujian
description: Siapkan alat, jalankan pengujian, dan periksa perubahan.
sidebar:
  order: 1
---

```sh
git clone https://github.com/yuna0x0/ink-luau
cd ink-luau
rokit install
```

[Rokit](https://github.com/rojo-rbx/rokit) menginstal alat-alat dengan versi yang tercantum di `rokit.toml`.

## Menjalankan pengujian

Pengujian yang sama berjalan di tiga lingkungan:

```sh
lune run tests/run
luau tests/run.luau
rojo build test.project.json -o test.rbxl
```

Buka `test.rbxl` di Roblox Studio, tekan Run, lalu baca jendela Output.

| Pengujian | Cara menjalankan |
| --- | --- |
| Server, klien, dan data simpanan | Build `tests/multiplayer` sebagai place dan `tests/multiplayer/plugin.project.json` sebagai plugin lokal, lalu buka place tersebut di Studio |
| roblox-ts | `pnpm install --frozen-lockfile` dan `pnpm test:roblox-ts`, lalu jalankan `build/ink-roblox-ts.rbxl` di Studio |
| Cakupan kode | `lune run tools/lune/coverage` |

## Memeriksa perubahan

```sh
stylua --check src tests tools/lune plugin roblox example site/src
selene src tests tools/lune plugin/core roblox/core
luau-lsp analyze --platform standard --ignore "tests/roblox*.luau" --ignore "tests/multiplayer/**" src tests plugin/core roblox/core
```

CI menjalankan pemeriksaan ini, pengujian di Lune dan Luau, serta build semua model dan place. CI tidak menjalankan Roblox Studio, jadi sebutkan di pull request apa yang sudah Anda periksa di sana.

## Konvensi

- `src` hanya memakai pustaka standar Luau.
- Perilaku mengikuti kompiler dan runtime resmi. Jika keduanya berbeda dari dokumentasi inkle, yang berlaku adalah perilaku programnya.
- Jika Anda mengubah API publik, ubah juga `index.d.ts`. Setiap anggota publik memerlukan komentar, karena referensi API dibuat dari komentar tersebut.
- Baca `agent/rules/sources.md` sebelum menyalin atau mem-port kode dari proyek lain.
