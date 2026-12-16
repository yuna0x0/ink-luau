---
title: Jeux Roblox
description: Exécutez une histoire pour chaque joueur sur le serveur et affichez-la sur le client.
sidebar:
  order: 2
---

`InkRoblox` exécute une histoire pour chaque joueur sur le serveur. Le client reçoit les lignes et les choix de son tour actuel, et renvoie un choix. Construisez le modèle avec `rojo build roblox.project.json -o InkRoblox.rbxm` et placez-le dans `ReplicatedStorage`.

## Serveur

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Un projet enregistré par le plugin Studio, ou toute histoire compilée en JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Commence au knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` s’exécute pour chaque joueur. Liez-y les fonctions et les observateurs. Toutes les options figurent dans la [référence de l’API](../../reference/server/#options).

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

[`DialogueView`](../dialogue/) est un exemple d’interface. Pour utiliser la vôtre, affichez-y `turn.lines` et `turn.choices`.

## Tours

Un tour comprend toutes les lignes jusqu’aux choix suivants ou jusqu’à la fin du contenu. Une conversation se termine par un tour sans choix. Sans chemin, `server:Start` reprend l’histoire là où elle en était.

Pour modifier l’histoire entre les tours, utilisez `server:GetStory(player)`, par exemple dans `onTurn` :

```luau
server:GetStory(player).variablesState.trips = 3
```

## Sauvegardes

Passez un data store pour conserver l’histoire de chaque joueur :

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

Le serveur sauvegarde toutes les minutes, quand le joueur part et quand le serveur s’arrête. Tant qu’un joueur est sur un serveur, les autres serveurs ne peuvent pas charger la même sauvegarde. `server:Save(player)` sauvegarde immédiatement.

## Limites et vérifications

- L’histoire compilée et l’état restent sur le serveur. Un client ne peut envoyer que le numéro de son tour et l’index d’un choix, au maximum 5 fois par seconde en moyenne, et jusqu’à 10 fois en succession rapide.
- Toutes les histoires réunies utilisent au maximum environ 4 millisecondes par frame.
- Un tour s’arrête après 2 secondes de calcul ou 500 lignes. L’histoire revient alors à son dernier tour, et `onError` en reçoit la raison.
- Un texte saisi par un joueur doit passer par le filtre de texte de Roblox avant que l’histoire ne l’affiche à d’autres joueurs.

## Exemple

La place d’exemple contient deux personnages, une boutique, un objet dans le sac à dos, un son de frappe et une caméra qui suit le personnage qui parle :

```sh
rojo build example.project.json -o example.rbxl
```

Ouvrez-la dans Studio et cliquez sur Play. Ses scripts se trouvent dans le dossier [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
