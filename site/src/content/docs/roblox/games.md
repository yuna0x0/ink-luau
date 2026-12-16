---
title: Roblox games
description: Run a story for every player on the server and show it on the client.
sidebar:
  order: 2
---

`InkRoblox` runs a story for each player on the server. The client gets the lines and choices of its current turn and sends back a choice. Build the model with `rojo build roblox.project.json -o InkRoblox.rbxm` and put it in `ReplicatedStorage`.

## Server

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- A project saved by the Studio plugin, or any compiled story as JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Starts at the knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` runs for each player. Bind functions and observers there. All options are in the [API reference](../../reference/server/#options).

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

[`DialogueView`](../dialogue/) is a sample interface. To use your own, show `turn.lines` and `turn.choices` in it.

## Turns

A turn is all lines up to the next choices, or up to the end of the content. A conversation ends with a turn without choices. `server:Start` without a path goes on where the story was.

To change the story between turns, use `server:GetStory(player)`, for example in `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Saves

Pass a data store to keep the story of each player:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

The server saves every minute, when the player leaves and when the server closes. While a player is on one server, others cannot load the same save. `server:Save(player)` saves at once.

## Limits and checks

- The compiled story and the state stay on the server. A client can only send the number of its turn and the index of a choice, at most 5 times per second on average, with up to 10 in quick succession.
- All stories together use at most about 4 milliseconds per frame.
- A turn stops after 2 seconds of work or 500 lines. The story then goes back to its last turn, and `onError` gets the reason.
- Text that a player typed has to pass Roblox's text filter before the story shows it to others.

## Example

The example place has two characters, a shop, an item in the backpack, a typing sound and a camera that follows the speaker:

```sh
rojo build example.project.json -o example.rbxl
```

Open it in Studio and press Play. Its scripts are in the folder [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
