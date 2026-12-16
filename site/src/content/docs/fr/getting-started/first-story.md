---
title: Première histoire
description: Compilez une histoire, affichez ses lignes et faites un choix.
sidebar:
  order: 3
---

Ce programme compile une histoire et la joue jusqu’à la fin. Il fait toujours le premier choix.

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

-- Lève une erreur si la source n’est pas valide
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

Il affiche :

```
The ferry is here. A ticket is 3 coins.

1	Buy a ticket
2	Wait
You have 2 coins left.
```

Toute histoire se joue avec cette boucle :

1. Tant que [`canContinue`](../../reference/story/#cancontinue) est vrai, [`Continue`](../../reference/story/#continue) renvoie la ligne suivante, qui se termine par un saut de ligne.
2. Ensuite, [`currentChoices`](../../reference/story/#currentchoices) contient les choix du joueur. S’il n’y en a aucun, l’histoire est terminée.
3. [`ChooseChoiceIndex`](../../reference/story/#choosechoiceindex) fait un choix, et l’histoire peut continuer.

## Compiler une seule fois

Un jeu est généralement livré avec l’histoire compilée plutôt qu’avec sa source. `story:ToJson()` la renvoie, et la [commande `compile`](../../guides/command-line/) l’écrit dans un fichier :

```luau
local story = ink.Story.new(json)
```

Ensuite, découvrez comment [relier une histoire à un jeu](../../guides/game/), ou comment en exécuter une pour chaque joueur d’un [jeu Roblox](../../roblox/games/).
