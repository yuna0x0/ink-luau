---
title: Roblox-Spiele
description: Führe auf dem Server für jeden Spieler eine Geschichte aus und zeige sie auf dem Client an.
sidebar:
  order: 2
---

`InkRoblox` führt auf dem Server für jeden Spieler eine Geschichte aus. Der Client erhält die Zeilen und Auswahlmöglichkeiten seines aktuellen Zugs und sendet eine Auswahl zurück. Baue das Modell mit `rojo build roblox.project.json -o InkRoblox.rbxm` und lege es in `ReplicatedStorage` ab.

## Server

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Ein vom Studio-Plugin gespeichertes Projekt oder eine beliebige kompilierte Geschichte als JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Beginnt am Knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` wird für jeden Spieler ausgeführt. Binde dort Funktionen und Beobachter. Alle Optionen stehen in der [API-Referenz](../../reference/server/#options).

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

[`DialogueView`](../dialogue/) ist eine Beispieloberfläche. Wenn du deine eigene verwenden möchtest, zeige darin `turn.lines` und `turn.choices` an.

## Züge

Ein Zug umfasst alle Zeilen bis zu den nächsten Auswahlmöglichkeiten oder bis zum Ende des Inhalts. Ein Gespräch endet mit einem Zug ohne Auswahlmöglichkeiten. `server:Start` ohne Pfad macht dort weiter, wo die Geschichte war.

Um die Geschichte zwischen Zügen zu ändern, verwende `server:GetStory(player)`, zum Beispiel in `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Spielstände

Übergib einen Data Store, um die Geschichte jedes Spielers zu behalten:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

Der Server speichert jede Minute sowie dann, wenn der Spieler das Spiel verlässt oder der Server geschlossen wird. Solange ein Spieler auf einem Server ist, können andere Server denselben Spielstand nicht laden. `server:Save(player)` speichert sofort.

## Grenzen und Prüfungen

- Die kompilierte Geschichte und der Zustand bleiben auf dem Server. Ein Client kann nur die Nummer seines Zugs und den Index einer Auswahl senden, im Durchschnitt höchstens 5-mal pro Sekunde, mit bis zu 10 kurz hintereinander.
- Alle Geschichten zusammen benötigen höchstens etwa 4 Millisekunden pro Frame.
- Ein Zug wird nach 2 Sekunden Arbeit oder 500 Zeilen angehalten. Die Geschichte kehrt dann zu ihrem letzten Zug zurück, und `onError` erhält den Grund.
- Text, den ein Spieler eingegeben hat, muss durch den Textfilter von Roblox laufen, bevor die Geschichte ihn anderen anzeigt.

## Beispiel

Der Beispiel-Place enthält zwei Figuren, einen Laden, einen Gegenstand im Rucksack, einen Tippsound und eine Kamera, die dem Sprecher folgt:

```sh
rojo build example.project.json -o example.rbxl
```

Öffne ihn in Studio und drücke Play. Seine Skripte liegen im Ordner [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
