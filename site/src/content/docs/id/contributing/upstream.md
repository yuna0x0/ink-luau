---
title: Membandingkan dengan ink resmi
description: Cara port ini diuji terhadap kompiler dan runtime inkle.
sidebar:
  order: 3
---

Cerita di `tests/stories` dikompilasi dan dimainkan oleh program C# resmi. Pengujian membandingkan JSON hasil kompilasi, teks, tag, pilihan, eror, dan data simpanan dari port ini dengan keluaran program tersebut.

## Menambahkan cerita

1. Tambahkan folder ke `tests/stories/cases` dengan sebuah `story.ink` seperti yang lain.
2. Letakkan salinan [ink](https://github.com/inkle/ink) di samping repositori ini, pada commit yang tercantum di `agent/knowledge/upstream.md`.
3. Dengan .NET 8 SDK atau yang lebih baru, buat ulang hasil yang diharapkan:

   ```sh
   cd tools/reference
   dotnet build -c Release
   dotnet bin/Release/net8.0/ink-reference.dll tests ../../tests
   ```

4. Jalankan pengujian.

## Mengikuti versi baru ink

`agent/knowledge/upstream.md` menyebutkan commit yang di-port dan memuat langkah-langkahnya. Singkatnya: baca perubahan pada `ink-engine-runtime` dan `compiler` sejak commit tersebut, port perubahan itu, tambahkan cerita untuk perilaku baru, lalu buat ulang hasilnya.
