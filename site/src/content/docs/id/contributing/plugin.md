---
title: Plugin Studio
description: Mengembangkan plugin dan terjemahannya.
sidebar:
  order: 4
---

## Build

```sh
rojo build plugin.project.json -o InkStudio.rbxm
```

Salin file tersebut ke folder Plugins lokal Studio. Bagian tanpa API Studio, seperti penyorotan sintaks, saran, dan pratinjau, ada di `plugin/core` dan diuji di `tests/authoring.luau`. Periksa sisanya secara manual di Studio, dengan tema terang dan gelap serta pada ukuran jendela terkecil.

## Menerjemahkan

Setiap bahasa adalah satu file di `plugin/core/languages` dengan kunci yang sama seperti `en.luau`.

- Untuk memperbaiki terjemahan, ubah file bahasanya.
- Untuk menambahkan bahasa, salin `en.luau`, beri nama sesuai locale-nya, lalu tambahkan ke `Language.all` di `plugin/core/Language.luau`.
- Pertahankan `{name}` di dalam teks: bagian ini diganti dengan sebuah nilai.
- Istilah ink, seperti knot dan divert, tetap dalam bahasa Inggris.

Pengujian memeriksa bahwa setiap bahasa memiliki semua kunci dan nilai. Terjemahan dibuat dengan AI dan belum ditinjau oleh penutur asli. Koreksi dipersilakan.
