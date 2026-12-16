---
title: Plugin Studio
description: Tulis, pratinjau, dan simpan cerita ink di Roblox Studio.
sidebar:
  order: 1
---

## Instalasi

1. Build plugin dengan `rojo build plugin.project.json -o InkStudio.rbxm`.
2. Salin `InkStudio.rbxm` ke folder Plugins lokal Studio dan mulai ulang Studio.
3. Dalam mode edit, buka **ink** di toolbar Plugins.

## Menulis cerita

- Coba contohnya, klik **Baru** untuk cerita baru, atau klik **Impor** untuk memilih file `.ink` dalam UTF-8. Pilih file utama dan semua file yang disertakannya sekaligus. Nama file harus unik di semua folder.
- Plugin mulai dengan `main.ink` jika ada, atau dengan file pertama jika tidak ada. Pilih sebuah tab dan klik **Jadikan utama** untuk mengubahnya.
- Tab adalah file yang terbuka. **×** menutup tab, dan filenya tetap ada di proyek. Tombol daftar di depan tab menampilkan semua file proyek. Buka file di sana, atau klik **Ganti nama** atau **Hapus**. Klik dua kali pada tab juga mengganti nama filenya. File yang dihapus hilang dari place saat Anda menyimpan.
- **+** menambahkan file, beserta baris `INCLUDE`-nya di file utama. Mengganti nama atau menghapus file juga mengubah baris yang menyertakannya. File utama tidak dapat dihapus.
- Klik sebuah saran untuk menyisipkannya, dan klik pesan di bagian bawah untuk melompat ke barisnya. Baris dan kolom kursor ditampilkan di sudut bawah.

## Pratinjau

Pratinjau diperbarui setelah Anda berhenti mengetik sejenak dan mempertahankan pilihan yang sudah dibuat.

- **Mainkan** memilih knot atau stitch sebagai titik awal.
- **Kembali** membawa Anda ke pilihan sebelumnya.
- **Status** menampilkan variabel.

Pratinjau tidak memiliki fungsi-fungsi game. Fungsi `EXTERNAL` memakai [fungsi cadangannya di ink](../../guides/game/#external-functions).

## Menyimpan

Klik **Simpan** setelah cerita berhasil dikompilasi, lalu simpan place di Studio. Sebelum itu, perubahan hanya ada di memori. File yang Anda impor tidak berubah.

Proyek ada di Explorer, di bawah `ServerStorage.InkStories`. Klik dua kali salah satu filenya untuk membukanya di editor ink. File tersebut adalah module script tanpa kode, jadi Studio mungkin meminta Anda mengizinkan plugin menambahkan skrip. Untuk membuka editor dengan tombol, atur tombol untuk **Buka editor ink** di **File > Customize Shortcuts**.

## Menggunakan cerita dalam game

`Stories.read` mengembalikan cerita terkompilasi dari sebuah proyek, untuk [`Server`](../games/) atau untuk `ink.Story.new`:

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Stories = require(ReplicatedStorage.InkRoblox.Stories)
local json = Stories.read(ServerStorage.InkStories.main)
```

## Bahasa

Plugin memakai bahasa Studio (**File > Studio Settings**, **Language**): Jerman, Inggris, Spanyol, Prancis, Indonesia, Italia, Jepang, Korea, Polandia, Portugis Brasil, Thai, Turki, Vietnam, serta Tionghoa Sederhana dan Tradisional. Untuk bahasa lain, plugin tampil dalam bahasa Inggris. Mulai ulang Studio setelah mengubahnya. Pesan dari kompiler ink berbahasa Inggris.
