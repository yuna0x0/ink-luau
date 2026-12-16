---
title: Pengantar
description: Apa itu ink dan ink-luau, dan apa yang Anda perlukan untuk proyek Anda.
sidebar:
  order: 1
---

[ink](https://www.inklestudios.com/ink/) adalah bahasa skrip dari inkle untuk cerita dengan pilihan. Sebuah cerita adalah file teks yang juga memuat cabang, variabel, dan logikanya:

```ink
The last ferry of the day waits at the pier.
* [Go aboard] You step onto the deck.
* [Wait] The ferry leaves without you.
- -> END
```

ink-luau adalah port buatan komunitas dari kompiler dan runtime ink ke Luau. Game meminta baris berikutnya dan pilihan saat ini dari cerita, lalu menentukan cara menampilkannya.

## Apa yang digunakan

| Yang ingin Anda lakukan | Gunakan |
| --- | --- |
| Memainkan cerita di program Luau apa pun | [Modul ink](../../guides/play/) |
| Menulis cerita di Roblox Studio | [Plugin Studio](../../roblox/studio-plugin/) |
| Menjalankan percakapan di game Roblox | [InkRoblox](../../roblox/games/), yang berisi modul ink |
| Menulis game dalam TypeScript | [Paket npm](../../roblox/roblox-ts/) |
| Mengompilasi cerita di baris perintah | [Perintah Lune](../../guides/command-line/) |

## Kompatibilitas

- Port ini mengikuti ink 1.2.1 ditambah satu commit ([`4011b8c`](https://github.com/inkle/ink/commit/4011b8c0a01828c61dd2331613c1038a3a5f294b)).
- Cerita yang dikompilasi oleh inklecate atau Inky dapat dimuat jika formatnya versi 18 hingga 21.
- Data simpanan memakai format runtime resmi, versi 10.
- Modul ink hanya memakai pustaka standar Luau. Modul ini diuji di Roblox Studio, Lune, dan baris perintah Luau.

## Langkah berikutnya

- [Instal](../installation/) pustakanya, lalu [buat cerita pertama](../first-story/).
- Baru mengenal ink? Ikuti [tur ink](../tour/) atau buka [playground](../../playground/).
