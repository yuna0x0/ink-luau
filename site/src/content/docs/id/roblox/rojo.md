---
title: Rojo dan editor lain
description: Simpan file ink di disk, edit di editor lain, dan bangun ke dalam place dengan Rojo.
sidebar:
  order: 6
---
Proyek editor adalah sebuah folder di `ServerStorage > InkStories`. Proyek [Rojo](https://rojo.space) dapat membangun folder yang sama dari file, sehingga cerita dapat ditulis di editor lain.

## File

```text
default.project.json
main.ink.json
story/main.ink
story/chapter.ink
```

Simpan file ink sebuah cerita dalam satu folder. `INCLUDE chapter.ink` menemukan file berdasarkan namanya.

Simpan file sebagai UTF-8. Akhir baris boleh LF atau CRLF, dan byte order mark (BOM) di awal file diterima. Rojo menolak file teks dengan pengodean lain.

## File proyek

```json
{
	"name": "story",
	"syncRules": [
		{ "pattern": "*.ink", "use": "text", "suffix": "" },
		{ "pattern": "*.ink.json", "use": "text", "suffix": ".ink.json" }
	],
	"tree": {
		"$className": "DataModel",
		"ServerStorage": {
			"InkStories": {
				"$className": "Folder",
				"$attributes": { "InkStoriesRoot": true },
				"Story": {
					"$className": "Folder",
					"$attributes": { "InkProject": true, "InkProjectVersion": 1, "InkMain": "main.ink" },
					"Sources": { "$path": "story" },
					"Compiled": { "$path": "main.ink.json" }
				}
			}
		}
	}
}
```

- `"suffix": ""` mempertahankan `.ink` pada nama setiap file. Tanpa itu, Rojo menamai objeknya `main` dan `chapter`, dan editor tidak dapat membuka proyek.
- `InkMain` adalah nama file utama.
- `Compiled` adalah cerita yang dijalankan game. Tanpa entri ini, place hanya berisi file ink: buka proyek di editor lalu pilih **Simpan proyek ke place** untuk membangun cerita.

## Membangun

```sh
ink-luau compile -o main.ink.json story/main.ink
rojo build -o game.rbxl
```

Perintah pertama dijelaskan di [Baris perintah](../../guides/command-line/). Jalankan keduanya lagi setelah file berubah.

Cerita yang disimpan dari editor di Studio mengubah place, bukan file.

## Sinkronisasi langsung

```sh
rojo serve
```

Hubungkan plugin Rojo di Studio. Perubahan yang kamu simpan ke file sampai ke place, dan proyek yang terbuka di editor mengikutinya. Teks yang belum kamu simpan di editor tetap ada. Jika file yang sama berubah di editor dan di disk, editor menyimpan teksmu sebagai draf lokal.

Selama proyek terbuka, editor juga menulis versi baru ke `Compiled` setelah perubahan seperti itu, sebagai satu langkah yang bisa dibatalkan Studio. Versi itu dibuat dari file yang tersimpan. Teks yang belum disimpan di editor tidak termasuk. File yang tidak bisa dikompilasi membiarkan versi tersimpan apa adanya. Untuk mematikannya, hapus centang **Bangun ulang setelah perubahan dari luar** di pengaturan editor.

Status **Tersimpan. Game memakai versi lama.** berarti `Compiled` lebih lama daripada file ink. Jalankan lagi perintah kompilasi. Jika file proyek tidak punya entri `Compiled`, pilih **Simpan proyek ke place**.

Saat Rojo terhubung, Rojo menimpa apa yang disimpan editor dengan isi file. Buat perubahan yang ingin kamu pertahankan di file. Ini termasuk `Compiled` jika file proyek punya entri untuknya.
