---
title: Memainkan cerita
description: Baca baris dan pilihan, simpan kemajuan, dan jaga agar game tetap responsif.
sidebar:
  order: 2
---

```luau
local story = ink.Story.new(json)

while story.canContinue do
	local line = story:Continue()
	print(line, story.currentTags)
end
for _, choice in story.currentChoices do
	print(choice.index, choice.text, choice.tags)
end
story:ChooseChoiceIndex(1)
```

Nama-namanya sama dengan runtime C#, jadi [Running your ink](https://github.com/inkle/ink/blob/master/Documentation/RunningYourInk.md) dari inkle juga berlaku.

## Perbedaan dari C#

- Indeks pilihan pertama adalah 1. Data simpanan tetap memakai penomoran C#, sehingga berfungsi di keduanya.
- Event seperti `onError` adalah field yang berisi satu fungsi.
- Angka Luau yang bulat menjadi integer ink. Lihat [Angka dan daftar](../values/).
- `EvaluateFunction` mengembalikan hasil dan teks yang dicetak.

## Menangani eror

Atur `onError` untuk menerima eror dan peringatan dari cerita. Tanpa itu, `Continue` memunculkannya sebagai eror Luau.

```luau
story.onError = function(message, errorType)
	warn(errorType, message)
end
```

Setelah `"Error"`, flow cerita saat ini berhenti. Setelah `"Warning"`, flow tetap berlanjut.

## Memulai dari sebuah knot

`ChoosePathString` melompat ke sebuah knot atau stitch. Argumen selanjutnya diteruskan ke parameternya:

```luau
story:ChoosePathString("shop.counter")
story:ChoosePathString("greet", true, "Mira")
```

## Menyimpan dan memuat

`story.state` adalah kemajuan pemain:

```luau
local saved = story.state:ToJson()

local story = ink.Story.new(json)
story.state:LoadJson(saved)
```

Data simpanan berisi variabel, jumlah kunjungan, flow, dan pilihan saat ini, tetapi tidak berisi cerita itu sendiri. Data simpanan yang tidak valid memunculkan eror dan tidak mengubah state.

:::caution
Muat hanya data simpanan yang berasal dari penyimpanan Anda sendiri. Data simpanan dapat mengatur variabel apa pun di dalam cerita.
:::

## Membatasi waktu

Cerita dapat memiliki perhitungan yang panjang, atau loop tanpa akhir. `ContinueAsync` berhenti setelah sejumlah milidetik dan melanjutkan baris yang sama pada panggilan berikutnya:

```luau
-- Sekali per frame
if story.canContinue then
	story:ContinueAsync(4)
	if story.asyncContinueComplete then
		print(story.currentText)
	end
end
```

`canContinue` tetap bernilai true sampai barisnya selesai.

## Flow

Flow (alur) adalah posisi terpisah di dalam cerita yang sama dan berbagi variabel cerita tersebut, misalnya dua percakapan pada waktu yang sama:

```luau
story:SwitchFlow("radio")
story:ChoosePathString("radio_news")
print(story:Continue())
story:SwitchToDefaultFlow()
```
