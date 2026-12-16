---
title: Juegos de Roblox
description: Ejecuta una historia para cada jugador en el servidor y muéstrala en el cliente.
sidebar:
  order: 2
---

`InkRoblox` ejecuta una historia para cada jugador en el servidor. El cliente recibe las líneas y las opciones de su turno actual y envía de vuelta una elección. Genera el modelo con `rojo build roblox.project.json -o InkRoblox.rbxm` y ponlo en `ReplicatedStorage`.

## Servidor

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Un proyecto guardado con el plugin de Studio, o cualquier historia compilada como JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Empieza en el knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` se ejecuta para cada jugador. Vincula ahí las funciones y los observadores. Todas las opciones de configuración están en la [referencia de la API](../../reference/server/#options).

## Cliente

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

[`DialogueView`](../dialogue/) es una interfaz de muestra. Para usar la tuya, muestra en ella `turn.lines` y `turn.choices`.

## Turnos

Un turno comprende todas las líneas hasta las siguientes opciones o hasta el final del contenido. Una conversación termina con un turno sin opciones. `server:Start` sin una ruta continúa donde estaba la historia.

Para cambiar la historia entre turnos, usa `server:GetStory(player)`, por ejemplo en `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Partidas guardadas

Pasa un almacén de datos (data store) para conservar la historia de cada jugador:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

El servidor guarda cada minuto, cuando el jugador sale y cuando el servidor se cierra. Mientras un jugador está en un servidor, los demás servidores no pueden cargar la misma partida guardada. `server:Save(player)` guarda de inmediato.

## Límites y comprobaciones

- La historia compilada y el estado permanecen en el servidor. Un cliente solo puede enviar el número de su turno y el índice de una opción, como máximo 5 veces por segundo de media, con ráfagas de hasta 10.
- Todas las historias juntas usan como máximo unos 4 milisegundos por fotograma.
- Un turno se detiene después de 2 segundos de trabajo o 500 líneas. La historia vuelve entonces a su último turno, y `onError` recibe el motivo.
- El texto que haya escrito un jugador tiene que pasar por el filtro de texto de Roblox antes de que la historia lo muestre a otros.

## Ejemplo

El place (lugar) de ejemplo tiene dos personajes, una tienda, un objeto en la mochila, un sonido de escritura y una cámara que sigue a quien habla:

```sh
rojo build example.project.json -o example.rbxl
```

Ábrelo en Studio y presiona Play. Sus scripts están en la carpeta [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
