---
title: Baris perintah
description: Kompilasi cerita dan kumpulkan teks untuk diterjemahkan dengan Lune.
sidebar:
  order: 5
---

**Dari proyek Lune**

```sh
pesde add yuna0x0/ink_cli --target lune --dev --alias ink-luau
pesde install
ink-luau compile -o story.json story.ink
ink-luau strings story.json strings.csv
```

Repositori memiliki dua perintah untuk [Lune](https://lune-org.github.io/docs). Jalankan keduanya di folder repositori setelah `rokit install`.

## compile

Mengompilasi file ink ke JSON.

```sh
lune run tools/lune/compile ferry.ink
lune run tools/lune/compile -c -o story.json ferry.ink
```

| Opsi | Arti |
| --- | --- |
| `-o PATH` | File keluaran. Default: nama file masukan ditambah `.json` |
| `-c`, `--count-all-visits` | Menghitung kunjungan ke semua knot, stitch, pilihan, dan gather |

`INCLUDE` bersifat relatif terhadap folder file utama dan tidak dapat keluar dari folder itu.

File sumber menggunakan UTF-8. Akhir baris boleh LF atau CRLF, dan byte order mark (BOM) di awal file diterima. Kompilator juga membaca file UTF-16 dan UTF-32 dengan byte order mark, termasuk file yang dimuat oleh `INCLUDE`.

## strings

Mengumpulkan teks dari cerita terkompilasi ke dalam tabel untuk pelokalan Roblox.

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Jalankan lagi setelah cerita berubah: terjemahan yang sudah ada di file tetap dipertahankan. Lihat [Terjemahan](../../roblox/translations/).
