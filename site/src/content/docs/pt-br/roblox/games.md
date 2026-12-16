---
title: Jogos do Roblox
description: Execute uma história para cada jogador no servidor e mostre-a no cliente.
sidebar:
  order: 2
---

`InkRoblox` executa uma história para cada jogador no servidor. O cliente recebe as linhas e as escolhas do turno atual e envia de volta uma escolha. Gere o modelo com `rojo build roblox.project.json -o InkRoblox.rbxm` e coloque-o em `ReplicatedStorage`.

## Servidor

```luau
local InkRoblox = game:GetService("ReplicatedStorage").InkRoblox
local Server = require(InkRoblox.Server)
local Stories = require(InkRoblox.Stories)

local server = Server.new({
	-- Um projeto salvo pelo plugin do Studio, ou qualquer história compilada como JSON
	story = Stories.read(game:GetService("ServerStorage").InkStories.ferry),
	setup = function(player, story)
		story:BindExternalFunction("coins", function()
			return player.leaderstats.Coins.Value
		end, true)
	end,
})

-- Começa no knot `captain`
workspace.Captain.ProximityPrompt.Triggered:Connect(function(player)
	if not server:IsTalking(player) then
		server:Start(player, "captain")
	end
end)
```

`setup` é executado para cada jogador. Vincule ali as funções e os observadores. Todas as opções estão na [referência da API](../../reference/server/#options).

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

[`DialogueView`](../dialogue/) é uma interface de exemplo. Para usar a sua, mostre nela `turn.lines` e `turn.choices`.

## Turnos

Um turno é formado por todas as linhas até as próximas escolhas ou até o fim do conteúdo. Uma conversa termina com um turno sem escolhas. `server:Start` sem um caminho continua de onde a história estava.

Para alterar a história entre turnos, use `server:GetStory(player)`, por exemplo em `onTurn`:

```luau
server:GetStory(player).variablesState.trips = 3
```

## Dados salvos

Passe um armazenamento de dados (data store) para manter a história de cada jogador:

```luau
store = game:GetService("DataStoreService"):GetDataStore("Stories"),
```

O servidor salva a cada minuto, quando o jogador sai e quando o servidor é encerrado. Enquanto um jogador está em um servidor, os outros servidores não podem carregar os mesmos dados salvos. `server:Save(player)` salva imediatamente.

## Limites e verificações

- A história compilada e o estado permanecem no servidor. Um cliente só pode enviar o número do seu turno e o índice de uma escolha, no máximo 5 vezes por segundo em média, com rajadas de até 10.
- Todas as histórias juntas usam no máximo cerca de 4 milissegundos por quadro.
- Um turno para depois de 2 segundos de trabalho ou 500 linhas. A história então volta ao último turno, e `onError` recebe o motivo.
- O texto digitado por um jogador precisa passar pelo filtro de texto do Roblox antes que a história o mostre a outras pessoas.

## Exemplo

O place (lugar) de exemplo tem dois personagens, uma loja, um item na mochila, um som de digitação e uma câmera que segue quem está falando:

```sh
rojo build example.project.json -o example.rbxl
```

Abra-o no Studio e pressione Play. Os scripts dele estão na pasta [`example`](https://github.com/yuna0x0/ink-luau/tree/main/example).
