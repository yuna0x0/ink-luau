---
title: Kotak dialog
description: Tampilkan giliran dengan DialogueView, serta tambahkan suara, animasi, dan kamera.
sidebar:
  order: 3
---

`DialogueView` menampilkan baris-baris sebuah giliran satu per satu, lalu pilihannya. Modul ini berfungsi dengan mouse, sentuhan, keyboard, dan gamepad, serta menyesuaikan diri dengan ponsel, tablet, komputer, dan TV. Salin modulnya dan ubah agar sesuai dengan game Anda.

![Percakapan dengan kapten dalam game Roblox, dengan tiga pilihan](~/assets/screenshots/game.webp)

![Percakapan yang sama di ponsel](~/assets/screenshots/game-phone.webp)

## Pembicara

Sebuah tag menampilkan nama di atas teks:

```ink
The ferry leaves soon. # speaker: Captain
```

## Suara, animasi, dan kamera

`onLine` menerima setiap baris beserta tag-nya saat baris itu muncul, dan `onType` menerima setiap karakter:

```luau
DialogueView.new({
	parent = playerGui,
	onChoose = choose,
	onLine = function(line)
		for _, tag in line.tags do
			local name = string.match(tag, "^anim: (.*)$")
			if name then
				playAnimation(name)
			end
		end
	end,
	onType = function(line, character)
		if character ~= " " then
			typingSound:Play()
		end
	end,
})
```

`onType` tidak dipanggil untuk sisa baris yang diselesaikan langsung oleh pemain, atau saat gerakan dikurangi (reduced motion), karena teksnya muncul sekaligus.

## Tanpa server

Tampilan ini tidak bergantung pada `Server` dan `Client`. Cerita yang berjalan di klien dapat menampilkan barisnya dengan bentuk giliran yang sama:

```luau
view:Show({
	id = 1,
	lines = { { text = "Hello!", tags = { "speaker: Captain" } } },
	choices = { { index = 1, text = "Hi.", tags = {} } },
})
```

Jalankan cerita di klien hanya jika cerita itu tidak memiliki efek permanen, karena pemain dapat mengubah apa yang dilakukan klien mereka.

Semua opsi dan metode ada di [referensi API](../../reference/dialogue-view/).
