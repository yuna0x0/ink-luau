---
title: Primera historia
description: Compila una historia, imprime sus líneas y elige una opción.
sidebar:
  order: 3
---

Este programa compila una historia y la ejecuta hasta el final. Siempre elige la primera opción.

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

-- Lanza un error si el código fuente no es válido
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

Imprime:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Todas las historias se ejecutan con este bucle:

1. Mientras [`canContinue`](../../reference/story/#cancontinue) sea verdadero, [`Continue`](../../reference/story/#continue) devuelve la siguiente línea, que termina con un salto de línea.
2. Después, [`currentChoices`](../../reference/story/#currentchoices) contiene las opciones del jugador. Si no hay ninguna, la historia ha terminado.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) elige una opción y la historia puede continuar.

## Compilar una sola vez

Un juego suele distribuirse con la historia compilada en lugar del código fuente. `story:ToJson()` la devuelve, y el [comando `compile`](../../guides/command-line/) la escribe en un archivo:

```luau
local story = ink.Story.new(json)
```

A continuación, consulta cómo [conectar una historia con un juego](../../guides/game/) o cómo ejecutar una para cada jugador de un [juego de Roblox](../../roblox/games/).
