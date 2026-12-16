---
title: Gry Roblox
description: Uruchamiaj na serwerze historię dla każdego gracza i pokazuj ją na kliencie.
sidebar:
  order: 2
---

`InkRoblox` uruchamia na serwerze historię dla każdego gracza. Klient otrzymuje linie i wybory swojej bieżącej tury i odsyła wybór. Zbuduj model poleceniem `rojo build roblox.project.json -o InkRoblox.rbxm` i umieść go w `ReplicatedStorage`.

## Serwer

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Projekt zapisany przez wtyczkę do Studio albo dowolna skompilowana historia w formacie JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Zaczyna od knotu `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` jest wykonywane dla każdego gracza. Powiąż w nim funkcje i obserwatory. Wszystkie opcje opisuje [dokumentacja API](../../reference/server/#options).

## Klient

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

[`DialogueView`](../dialogue/) to przykładowy interfejs. Aby użyć własnego, pokaż w nim `turn.lines` i `turn.choices`.

## Tury

Tura to wszystkie linie do następnych wyborów albo do końca treści. Rozmowa kończy się turą bez wyborów. `server:Start` bez ścieżki kontynuuje historię od miejsca, w którym się zatrzymała.

Aby zmienić historię między turami, użyj `server:GetStory(player)`, na przykład w `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Zapisy

Przekaż magazyn danych (data store), aby zachować historię każdego gracza:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

Serwer zapisuje co minutę, a także gdy gracz wychodzi i gdy serwer się zamyka. Dopóki gracz jest na jednym serwerze, inne nie mogą wczytać tego samego zapisu. `server:Save(player)` zapisuje od razu.

## Limity i kontrole

- Skompilowana historia i stan pozostają na serwerze. Klient może wysłać tylko numer swojej tury i indeks wyboru, średnio najwyżej 5 razy na sekundę, przy czym do 10 razy w krótkim odstępie czasu.
- Wszystkie historie razem zużywają najwyżej około 4 milisekund na klatkę.
- Tura zatrzymuje się po 2 sekundach pracy lub 500 liniach. Historia wraca wtedy do swojej ostatniej tury, a `onError` otrzymuje przyczynę.
- Tekst wpisany przez gracza musi przejść przez filtr tekstu Roblox, zanim historia pokaże go innym.

## Przykład

Przykładowe miejsce zawiera dwie postacie, sklep, przedmiot w plecaku, dźwięk pisania i kamerę, która podąża za osobą mówiącą:

```sh
rojo build example.project.json -o example.rbxl
```

Otwórz je w Studio i naciśnij Play. Jego skrypty są w folderze [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
