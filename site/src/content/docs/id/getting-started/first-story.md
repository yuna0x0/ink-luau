---
title: Cerita pertama
description: Kompilasi sebuah cerita, cetak baris-barisnya, dan buat pilihan.
sidebar:
  order: 3
---

Program ini mengompilasi sebuah cerita dan memainkannya sampai akhir. Program selalu mengambil pilihan pertama.

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- Memunculkan eror jika sumbernya tidak valid
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

Keluarannya:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Setiap cerita dimainkan dengan loop ini:

1. Selama [`canContinue`](../../reference/story/#cancontinue) bernilai true, [`Continue`](../../reference/story/#continue) mengembalikan baris berikutnya, yang diakhiri dengan ganti baris.
2. Setelah itu, [`currentChoices`](../../reference/story/#currentchoices) berisi pilihan untuk pemain. Jika kosong, cerita sudah berakhir.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) mengambil sebuah pilihan, lalu cerita dapat dilanjutkan.

## Kompilasi sekali saja

Game biasanya dirilis dengan cerita yang sudah dikompilasi, bukan sumbernya. `story:ToJson()` mengembalikan hasil kompilasi itu, dan [perintah `compile`](../../guides/command-line/) menulisnya ke sebuah file:

```luau
local story = ink.Story.new(json)
```

Selanjutnya, lihat cara [menghubungkan cerita ke game](../../guides/game/), atau cara menjalankan cerita untuk setiap pemain di [game Roblox](../../roblox/games/).
