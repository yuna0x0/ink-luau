---
title: Struktur
description: Letak setiap bagian di dalam repositori.
sidebar:
  order: 2
---

| Folder | Isi |
| --- | --- |
| `modules/ink/src` | Runtime, serta kompiler di `modules/ink/src/compiler` |
| `modules/roblox/src` | Lapisan Roblox. `modules/roblox/src/core` tidak memakai API Roblox |
| `modules/debugger` | Periksa variabel di Studio |
| `modules/cli` | Kompilasi cerita dan ekspor terjemahan |
| `starter` | Templat NPC dan dialog |
| `plugin` | Plugin Studio. `plugin/core` tidak memakai API Studio |
| `example` | Place contoh |
| `place` | Pengaturan yang dipakai bersama oleh semua place |
| `tests` | Pengujian, dengan cerita dan hasil yang diharapkan |
| `tools` | Perintah Lune, program referensi dalam C#, dan skrip lainnya |
| `site` | Situs ini |
| `agent` | Keputusan, riset, dan kemajuan proyek |

## Runtime dan kompiler

`modules/ink/src/init.luau` mengekspor API publik.

| Modul | Kegunaan |
| --- | --- |
| `Story` | Menjalankan konten dan menyediakan metode publik |
| `StoryState`, `CallStack`, `VariablesState`, `StatePatch` | Kemajuan pemain |
| `Objects`, `Path`, `Serialisation`, `SimpleJson` | Cerita terkompilasi dan JSON-nya |
| `NativeFunctions`, `Numbers`, `SeededRandom` | Operator, tipe angka, dan angka acak seperti di .NET |
| `InkList`, `ListDefinition`, `ListDefinitions` | Daftar |
| `HostValues` | Mengonversi antara nilai Luau dan nilai ink |
| `compiler/Parser`, `compiler/Expression`, `compiler/Source` | Membaca sumber ink |
| `compiler/Weave`, `compiler/Branches`, `compiler/Emitter` | Menulis objek runtime |

## Keputusan

`agent/decisions` berisi catatan bernomor untuk setiap keputusan besar, seperti API, tipe angka, editor, dan lapisan Roblox. Keputusan yang berubah mendapat catatan baru.
