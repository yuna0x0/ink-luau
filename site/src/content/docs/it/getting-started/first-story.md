---
title: La prima storia
description: Compila una storia, stampa le sue righe e fai una scelta.
sidebar:
  order: 3
---

Questo programma compila una storia e la esegue fino alla fine. Fa sempre la prima scelta.

```luau
local ink = require("./ink")

local source = [[
VAR coins = 5
The ferry is here. A ticket is 3 coins.
* [Buy a ticket]
	~ coins -= 3
	You have {coins} coins left.
* [Wait] You stay on the pier.
- -> END
]]

-- Genera un errore se il sorgente non è valido
local story = assert(ink.Compiler.new(source):Compile())

while true do
	while story.canContinue do
		print(story:Continue())
	end
	if #story.currentChoices == 0 then
		break
	end
	for _, choice in story.currentChoices do
		print(choice.index, choice.text)
	end
	story:ChooseChoiceIndex(1)
end
```

Il programma stampa:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Ogni storia si esegue con questo ciclo:

1. Finché [`canContinue`](../../reference/story/#cancontinue) è vero, [`Continue`](../../reference/story/#continue) restituisce la riga successiva, che termina con un'interruzione di riga.
2. Poi [`currentChoices`](../../reference/story/#currentchoices) contiene le scelte del giocatore. Se non ce ne sono, la storia è finita.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) fa una scelta, e la storia può continuare.

## Compilare una volta sola

Di solito un gioco include la storia compilata invece del suo sorgente. `story:ToJson()` la restituisce, e il [comando `compile`](../../guides/command-line/) la scrive in un file:

```luau
local story = ink.Story.new(json)
```

Ora puoi vedere come [collegare una storia a un gioco](../../guides/game/), oppure come eseguirne una per ogni giocatore di un [gioco Roblox](../../roblox/games/).
