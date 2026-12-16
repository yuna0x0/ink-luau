---
title: Menghubungkan cerita ke game
description: Panggil game dari cerita, serta baca atau ubah cerita dari game.
sidebar:
  order: 3
---

| Untuk | Gunakan |
| --- | --- |
| Memanggil game dari cerita | [Fungsi eksternal](#external-functions) |
| Menentukan cara sebuah baris ditampilkan | [Tag](#tags) |
| Berbagi nilai | [Variabel](#variables) |
| Menanyakan sesuatu kepada cerita | [Fungsi milik cerita](#functions-of-the-story) |

## Fungsi eksternal

Deklarasikan fungsinya di dalam cerita. Fungsi ink dengan nama yang sama menjadi fungsi cadangannya, untuk tempat yang tidak memiliki game, seperti pratinjau:

```ink
EXTERNAL give(item)

* [Take the key]
	~ give("Key")
	You take the key.
- -> END

=== function give(item)
~ return
```

Ikat fungsi Luau sebelum `Continue` pertama:

```luau
story:BindExternalFunction("give", function(item)
	table.insert(backpack, item)
end)
```

Fungsi ini menerima argumen secara langsung, dan dapat mengembalikan angka, teks, boolean, atau daftar. Fungsi ini sebaiknya tidak melakukan yield, karena cerita sedang berada di tengah sebuah langkah.

### Fungsi tanpa efek samping

Cerita berjalan sedikit lebih jauh dari baris yang ditampilkannya, untuk mengetahui apakah teks berikutnya termasuk baris yang sama. Secara default, fungsi eksternal tidak dipanggil lebih awal. Berikan `true` sebagai argumen terakhir untuk fungsi yang hanya mengembalikan nilai. Fungsi itu kemudian dapat dipanggil lebih awal dan lebih dari sekali:

```luau
story:BindExternalFunction("coins", function()
	return player.coins
end, true)
```

Gunakan perilaku default untuk semua yang mengubah game.

### Fungsi cadangan

Atur `story.allowExternalFunctionFallbacks = true` agar fungsi ink dipakai untuk semua yang tidak diikat. Jika tidak, `Continue` pertama menghasilkan eror untuk fungsi yang tidak ada.

## Tag

`currentTags` berisi tag dari baris saat ini, `choice.tags` berisi tag dari sebuah pilihan, dan `globalTags` berisi tag di awal cerita. Tag adalah teks tanpa bentuk yang baku. Bentuk yang umum adalah nama dengan sebuah nilai:

```ink
The door opens. # sound: door # speaker: Narrator
```

```luau
for _, tag in story.currentTags do
	local key, value = string.match(tag, "^(%w+): (.*)$")
	if key == "sound" then
		playSound(value)
	end
end
```

Tag dapat memuat nilai dari cerita, seperti `# mood: {mood}`.

## Variabel

```luau
story.variablesState.health = 10
print(story.variablesState.health)

story:ObserveVariable("health", function(name, value)
	updateHealthBar(value)
end)
```

Hanya variabel yang dideklarasikan cerita dengan `VAR` atau `LIST` yang dapat diatur atau dipantau. Fungsi pemantau dipanggil satu kali setelah `Continue`, dengan nilai terakhir.

## Fungsi milik cerita

```luau
local result, text = story:EvaluateFunction("price", "sword")
```

Kode ini memanggil `=== function price(item)` di dalam cerita. Nilai kedua adalah teks yang dicetak oleh fungsi tersebut.

## Keamanan

- Cerita hanya dapat memanggil fungsi yang diikat oleh game. Runtime tidak menjalankan kode dari cerita atau data simpanan, dan tidak mencari variabel global berdasarkan nama.
- Periksa argumen dari fungsi yang memiliki efek permanen, seperti yang Anda lakukan pada masukan lain.
- Dalam game multipemain, jalankan cerita di server. Lihat [Game Roblox](../../roblox/games/).
