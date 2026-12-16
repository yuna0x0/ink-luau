---
title: Roblox oyunları
description: Sunucuda her oyuncu için bir hikâye çalıştırın ve istemcide gösterin.
sidebar:
  order: 2
---

`InkRoblox`, sunucuda her oyuncu için bir hikâye çalıştırır. İstemci, geçerli turun satırlarını ve seçeneklerini alır ve yapılan seçimi geri gönderir. Modeli `rojo build roblox.project.json -o InkRoblox.rbxm` ile oluşturun ve `ReplicatedStorage` içine koyun.

## Sunucu

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Studio eklentisiyle kaydedilmiş bir proje veya JSON olarak derlenmiş herhangi bir hikâye
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- `captain` adlı knot'tan başlar
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` her oyuncu için çalışır. Fonksiyonları ve gözlemcileri orada bağlayın. Tüm ayarlar [API başvurusunda](../../reference/server/#options) yer alır.

## İstemci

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

[`DialogueView`](../dialogue/) örnek bir arayüzdür. Kendi arayüzünüzü kullanmak için `turn.lines` ve `turn.choices` içeriğini orada gösterin.

## Turlar

Tur, sonraki seçeneklere veya içeriğin sonuna kadar olan tüm satırlardır. Konuşma, seçeneği olmayan bir turla biter. `server:Start` yol belirtilmeden çağrılırsa hikâye kaldığı yerden devam eder.

Hikâyeyi turlar arasında değiştirmek için, örneğin `onTurn` içinde, `server:GetStory(player)` kullanın:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Kayıtlar

Her oyuncunun hikâyesini saklamak için bir veri deposu verin:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

Sunucu her dakika, oyuncu ayrıldığında ve sunucu kapandığında kaydeder. Bir oyuncu bir sunucudayken diğer sunucular aynı kaydı yükleyemez. `server:Save(player)` hemen kaydeder.

## Sınırlar ve denetimler

- Derlenmiş hikâye ve durum sunucuda kalır. İstemci yalnızca turunun numarasını ve bir seçeneğin dizinini gönderebilir; bunu ortalama olarak saniyede en fazla 5 kez, kısa sürede art arda ise en fazla 10 kez yapabilir.
- Tüm hikâyeler birlikte kare başına en fazla yaklaşık 4 milisaniye kullanır.
- Bir tur, 2 saniyelik çalışmadan veya 500 satırdan sonra durur. Hikâye o zaman son turuna döner ve nedeni `onError` alır.
- Oyuncunun yazdığı metin, hikâye onu başkalarına göstermeden önce Roblox'un metin filtresinden geçmelidir.

## Örnek

Örnek place'te iki karakter, bir dükkân, sırt çantasında bir eşya, bir yazma sesi ve konuşanı izleyen bir kamera vardır:

```sh
rojo build example.project.json -o example.rbxl
```

Studio'da açın ve Play düğmesine basın. Betikleri [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example) klasöründedir.
