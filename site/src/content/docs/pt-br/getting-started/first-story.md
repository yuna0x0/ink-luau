---
title: Primeira história
description: Compile uma história, imprima suas linhas e faça uma escolha.
sidebar:
  order: 3
---

Este programa compila uma história e a executa até o fim. Ele sempre faz a primeira escolha.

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

-- Gera um erro se o código-fonte não for válido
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

Ele imprime:

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Todas as histórias são executadas com este loop:

1. Enquanto [`canContinue`](../../reference/story/#cancontinue) for verdadeiro, [`Continue`](../../reference/story/#continue) retorna a próxima linha, que termina com uma quebra de linha.
2. Depois, [`currentChoices`](../../reference/story/#currentchoices) contém as escolhas do jogador. Se não houver nenhuma, a história terminou.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) faz uma escolha, e a história pode continuar.

## Compilar uma só vez

Um jogo geralmente é distribuído com a história compilada em vez do código-fonte. `story:ToJson()` a retorna, e o [comando `compile`](../../guides/command-line/) a grava em um arquivo:

```luau
local story = ink.Story.new(json)
```

A seguir, veja como [conectar uma história a um jogo](../../guides/game/) ou como executar uma para cada jogador de um [jogo do Roblox](../../roblox/games/).
