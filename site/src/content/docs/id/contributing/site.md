---
title: Situs ini
description: Mengembangkan dokumentasi dan playground.
sidebar:
  order: 5
---

Situs ini dibuat dengan [Astro](https://astro.build) dan [Starlight](https://starlight.astro.build). Diperlukan Node 22.12 atau yang lebih baru dan [pnpm](https://pnpm.io).

```sh
cd site
pnpm install
pnpm dev
```

| Perintah | Kegunaan |
| --- | --- |
| `pnpm dev` | Menjalankan situs di komputer Anda dan mengikuti perubahan halaman |
| `pnpm build` | Menulis situs ke `site/dist` |
| `pnpm test` | Menjalankan mesin playground, serta memeriksa terjemahan dan tautan pada situs hasil build |
| `pnpm run deploy` | Mem-build, menguji, dan menerbitkan situs. Untuk pengelola proyek, setelah `pnpm wrangler login` |

## Halaman

- Panduan ada di `site/src/content/docs`.
- Halaman di `reference` ditulis oleh `tools/reference.mjs` dari tipe dan komentar di `modules/ink/src`, `modules/roblox/src`, dan `modules/ink/index.d.ts`. Ubah komentarnya di sana, bukan halamannya. Jalankan `pnpm prepare-files` untuk menulis ulang halaman-halaman itu.
- Buat tautan ke halaman lain dengan alamat relatif, seperti `../../guides/play/`.

## Terjemahan

Situs ini tersedia dalam bahasa-bahasa Roblox Studio. Referensi API hanya tersedia dalam bahasa Inggris.

- Halaman setiap bahasa ada di foldernya sendiri, seperti `site/src/content/docs/ja`. Halaman tanpa terjemahan ditampilkan dalam bahasa Inggris.
- Teks header, footer, dan playground ada di `site/src/content/i18n`.
- Cerita untuk playground ada di `site/src/playground/examples`.
- Istilah ink, seperti knot dan divert, tetap dalam bahasa Inggris. Kode sama di semua bahasa, kecuali komentarnya.
- Jika Anda mengubah halaman bahasa Inggris, ubah juga terjemahannya. `node tools/translations.mjs ja` membandingkan judul, kode, tautan, dan daftar suatu bahasa dengan halaman bahasa Inggris.

Terjemahan dibuat dengan AI dan belum ditinjau oleh penutur asli. Koreksi dipersilakan.

## Playground

`tools/engine.mjs` menggabungkan modul-modul `modules/ink/src` dengan build web resmi Luau menjadi satu skrip. Build web tersebut diunduh satu kali dan dicocokkan dengan checksum. Sebuah worker di browser memakai skrip itu untuk mengompilasi dan memainkan cerita, serta mengulangi pilihan setelah setiap perubahan.
