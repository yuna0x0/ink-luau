---
title: Giochi Roblox
description: Esegui una storia per ogni giocatore sul server e mostrala sul client.
sidebar:
  order: 2
---

`InkRoblox` esegue una storia per ogni giocatore sul server. Il client riceve le righe e le scelte del suo turno attuale e invia una scelta. Crea il modello con `rojo build roblox.project.json -o InkRoblox.rbxm` e mettilo in `ReplicatedStorage`.

## Server

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Un progetto salvato dal plugin per Studio, o qualsiasi storia compilata in JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Inizia dal knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` viene eseguito per ogni giocatore. Collega lì funzioni e osservatori. Tutte le opzioni sono nel [riferimento API](../../reference/server/#options).

## Client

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

[`DialogueView`](../dialogue/) è un'interfaccia di esempio. Per usare la tua, mostra al suo interno `turn.lines` e `turn.choices`.

## Turni

Un turno comprende tutte le righe fino alle scelte successive o fino alla fine del contenuto. Una conversazione termina con un turno senza scelte. `server:Start` senza un percorso riprende dal punto in cui era la storia.

Per modificare la storia tra un turno e l'altro, usa `server:GetStory(player)`, per esempio in `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Salvataggi

Passa un data store per conservare la storia di ogni giocatore:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

Il server salva ogni minuto, quando il giocatore esce e quando il server si chiude. Finché un giocatore è su un server, gli altri server non possono caricare lo stesso salvataggio. `server:Save(player)` salva subito.

## Limiti e controlli

- La storia compilata e lo stato restano sul server. Un client può inviare solo il numero del suo turno e l'indice di una scelta, al massimo 5 volte al secondo in media, e fino a 10 volte in rapida successione.
- Tutte le storie insieme usano al massimo circa 4 millisecondi per frame.
- Un turno si ferma dopo 2 secondi di elaborazione o 500 righe. La storia torna allora al suo ultimo turno, e `onError` riceve il motivo.
- Il testo scritto da un giocatore deve passare per il filtro del testo di Roblox prima che la storia lo mostri ad altri.

## Esempio

Il place di esempio contiene due personaggi, un negozio, un oggetto nello zaino, un suono di digitazione e una telecamera che segue chi parla:

```sh
rojo build example.project.json -o example.rbxl
```

Aprilo in Studio e premi Play. I suoi script sono nella cartella [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
