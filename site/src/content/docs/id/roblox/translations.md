---
title: Terjemahan
description: Terjemahkan baris dan pilihan dengan tabel pelokalan Roblox.
sidebar:
  order: 4
---

## Menandai teks

Beri kunci pada sebuah baris atau pilihan dengan tag `loc`, dan teruskan variabelnya dengan `arg`:

```ink
You have {coins} coins. # loc: purse # arg coins: {coins}
* [Goodbye. # loc: bye]
```

## Mengumpulkan teks

[Kompilasi ceritanya](../../guides/command-line/), lalu tulis sebuah tabel:

```sh
lune run tools/lune/strings story.ink.json strings.csv
```

Variabel muncul sebagai `{name}` di dalam tabel, dan terjemahan dapat meletakkannya di bagian lain kalimat. Tambahkan satu kolom untuk setiap bahasa dan impor filenya sebagai `LocalizationTable` di Studio. Jalankan lagi perintahnya setelah cerita berubah: terjemahan tetap dipertahankan.

## Menampilkan terjemahan

Di klien, berikan `translate` ke [kotak dialog](../dialogue/):

```luau
local Localisation = require(InkRoblox.Localisation)
local translator = Localisation.getTranslator()

DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	translate = function(item)
		return Localisation.translate(translator, item)
	end,
})
```

`getTranslator` memakai bahasa pemain lokal dan menunggu sampai tabel selesai dimuat. Teks tanpa kunci atau terjemahan ditampilkan seperti yang tertulis di dalam cerita.
