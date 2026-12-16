---
title: Mengompilasi cerita
description: Kompilasi sumber ink, tangani eror, dan sertakan file lain.
sidebar:
  order: 1
---

```luau
local compiler = ink.Compiler.new(source, { sourceFilename = "ferry.ink" })
local story = assert(compiler:Compile())
local json = story:ToJson()
```

`Compile` mengembalikan sebuah [`Story`](../../reference/story/) yang siap dimainkan. `ToJson` mengembalikan cerita terkompilasi dalam format kompiler resmi, sehingga runtime ink lain dapat memuatnya.

Semua opsi ada di [referensi API](../../reference/compiler/#compileroptions).

## Eror dan peringatan

Tanpa handler, eror di dalam sumber dimunculkan sebagai eror Luau. Dengan `errorHandler`, pesan dikirim ke sana dan `Compile` mengembalikan `nil` setelah terjadi eror:

```luau
local compiler = ink.Compiler.new(source, {
	sourceFilename = "ferry.ink",
	errorHandler = function(message, severity)
		print(message) -- ERROR: 'ferry.ink' line 4: ...
	end,
})
```

Tingkat keparahannya adalah `"Error"`, `"Warning"`, atau `"Author"` untuk baris `TODO:`. Kompiler berhenti pada eror pertama.

## Menyertakan file lain

Pustaka ini tidak membaca file. Untuk `INCLUDE`, berikan `fileHandler` dengan dua metode:

```luau
local files = {
	["main.ink"] = "INCLUDE shop.ink\n-> shop",
	["shop.ink"] = "=== shop ===\nThe shop is closed.\n-> END",
}

local compiler = ink.Compiler.new(files["main.ink"], {
	sourceFilename = "main.ink",
	fileHandler = {
		-- Mengubah nama setelah INCLUDE menjadi path atau kunci
		ResolveInkFilename = function(_, name)
			return name
		end,
		LoadInkFileContents = function(_, key)
			return files[key]
		end,
	},
})
```

[Perintah `compile`](../command-line/#compile) dan [plugin Studio](../../roblox/studio-plugin/) melakukan ini untuk Anda.

## Menghitung semua kunjungan

Cerita terkompilasi hanya menghitung kunjungan ke knot dan stitch yang jumlah kunjungannya dipakai oleh cerita. Atur `countAllVisits = true` jika game membaca jumlah kunjungan dengan [`VisitCountAtPathString`](../../reference/story-state/#visitcountatpathstring).
