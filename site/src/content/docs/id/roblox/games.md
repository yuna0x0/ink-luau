---
title: Game Roblox
description: Jalankan cerita untuk setiap pemain di server dan tampilkan di klien.
sidebar:
  order: 2
---

`InkRoblox` menjalankan cerita untuk setiap pemain di server. Klien menerima baris dan pilihan dari gilirannya saat ini, lalu mengirim kembali sebuah pilihan. Build modelnya dengan `rojo build roblox.project.json -o InkRoblox.rbxm` dan letakkan di `ReplicatedStorage`.

## Server

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Proyek yang disimpan oleh plugin Studio, atau cerita terkompilasi apa pun dalam bentuk JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Mulai dari knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` berjalan untuk setiap pemain. Ikat fungsi dan pemantau di sana. Semua opsi ada di [referensi API](../../reference/server/#options).

## Klien

```luau
local InkRoblox = game:GetService("ReplicatedStorage"):WaitForChild("InkRoblox")
local Client = require(InkRoblox.Client)
local DialogueView = require(InkRoblox.DialogueView)

local client
local view = DialogueView.new({
	parent = game:GetService("Players").LocalPlayer.PlayerGui,
	onChoose = function(index)
		client:Choose(index)
	end,
})
client = Client.new({
	onTurn = function(turn)
		view:Show(turn)
	end,
	onStop = function()
		view:Hide()
	end,
})
```

[`DialogueView`](../dialogue/) adalah antarmuka contoh. Untuk memakai antarmuka Anda sendiri, tampilkan `turn.lines` dan `turn.choices` di dalamnya.

## Giliran

Satu giliran adalah semua baris sampai pilihan berikutnya, atau sampai akhir konten. Percakapan berakhir dengan giliran tanpa pilihan. `server:Start` tanpa path melanjutkan cerita dari posisi terakhirnya.

Untuk mengubah cerita di antara giliran, gunakan `server:GetStory(player)`, misalnya di `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Data simpanan

Berikan sebuah data store untuk menyimpan cerita setiap pemain:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

Server menyimpan setiap menit, saat pemain keluar, dan saat server ditutup. Selama pemain berada di satu server, server lain tidak dapat memuat data simpanan yang sama. `server:Save(player)` menyimpan saat itu juga.

## Batas dan pemeriksaan

- Cerita terkompilasi dan state-nya tetap di server. Klien hanya dapat mengirim nomor gilirannya dan indeks sebuah pilihan, rata-rata paling banyak 5 kali per detik, dan paling banyak 10 kali berturut-turut dalam waktu singkat.
- Semua cerita bersama-sama memakai paling banyak sekitar 4 milidetik per frame.
- Giliran berhenti setelah 2 detik kerja atau 500 baris. Cerita kemudian kembali ke giliran terakhirnya, dan `onError` menerima alasannya.
- Teks yang diketik pemain harus melewati filter teks Roblox sebelum cerita menampilkannya kepada orang lain.

## Contoh

Place contoh memiliki dua karakter, sebuah toko, sebuah barang di ransel, suara ketikan, dan kamera yang mengikuti pembicara:

```sh
rojo build example.project.json -o example.rbxl
```

Buka di Studio dan tekan Play. Skripnya ada di folder [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
